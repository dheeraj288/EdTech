# frozen_string_literal: true
require 'openssl'
module BxBlockOrderManagement
  class AddProduct
    MINIMUM_ORDER_AMOUNT = 1
    attr_accessor :params, :quantity, :catalogue, :order, :user, :catalogue_variant, :ebook_id, :bundle_management_id, :shopping_cart_order_id

    def initialize(params, user, type)
      @params = params
      @type = type
      @shopping_cart_order_id = params[:shopping_cart_order_id]
      @shopping_cart_order = BxBlockShoppingCart::Order.find(@shopping_cart_order_id) rescue nil
      @user = user
      @tax_rate = fetch_tax_rate
    end

    def call
       if params[:shopping_cart_order_id].blank? && @type == "normal"
        OpenStruct.new(
          success?: false,
          data: nil,
          msg: "Your cart is empty",
          code: 404
        )
       elsif @type == "bundle" && params[:bundle_management_id].blank?
        return OpenStruct.new(success?: false, data: nil, msg: "Bundle management ID is missing", code: 400)
       elsif params[:bundle_management_id].present? && @type == "bundle"
        create_bundle_order        
       elsif params[:shopping_cart_order_id].present?
        create_order_item
       else
        return OpenStruct.new(success?: false, data: nil, msg: "Please provide valid parameters", code: 400)
      end
    end

    private

    def card_params
      {
        number: params[:number],
        exp_month: params[:exp_month],
        exp_year: params[:exp_year],
        cvc: params[:cvc]
      }
    end

    def create_order_item
      @order = Order.find_or_initialize_by(account_id: user.id, status: "created", shopping_cart_order_id: params[:shopping_cart_order_id])

      if @order.new_record?
        @order.amount = params[:amount]
        total = @shopping_cart_order.total_fees
        total_with_tax = calculate_total_with_tax(total)
        @order.total = sprintf('%.2f', total_with_tax)
        @order.school_id = user.school_id
        @order.save!
      end

      add_order_items if @order.persisted?
      @order.update(order_date: DateTime.now)
      @order.total = calculate_total_with_tax(@shopping_cart_order.total_fees)
      @order.save!

      if @order.total.to_i == 0
        @order.update(status: 'placed')
        @order.order_items.update(status: 'placed')
        update_user_verification_status
        return OpenStruct.new(success?: true, data: @order, code: 200)
      else
        data_hash = generate_data_hash(@order, @user)
        @order.update(payment_hash: data_hash[:hash])
        update_user_verification_status
        return OpenStruct.new(success?: true, data: data_hash, code: 200)       
      end
    end

    def add_order_items
      @shopping_cart_order.order_items.where(ebook_purchased_status: true).each do |item|
        existing_item = @order.order_items.find_by(ebook_id: item.ebook_id, bundle_management_id: item.bundle_management_id)
        unless existing_item
          @order.order_items.create(
          ebook_id: item.ebook_id
          )
        end

      end
    end

    def create_bundle_order
      ebooks = find_ebooks(params[:bundle_management_id]) if params[:bundle_management_id].present?
      total_amount = calculate_total_amount_bundle(ebooks)
      if ebooks && total_amount 
         add_bundle_items(ebooks)
      end

      if @order.order_date.nil?
          @order.update(order_date: DateTime.now)
      end
      @order.total = calculate_total_with_tax(total_amount).to_i
      @order.save!

      if @order.total.to_i == 0
        handle_zero_total_order
      elsif @order.total.to_i < MINIMUM_ORDER_AMOUNT
        return OpenStruct.new(success?: false, data: nil, msg: "Order amount is below the minimum allowed", code: 400)
      else
         data_hash = generate_data_hash(@order, @user)
         # byebug
         @order.update(payment_hash: data_hash[:hash])
         update_user_verification_status
         return OpenStruct.new(success?: true, data: data_hash, code: 200)      
      end
    end

    def add_bundle_items(ebooks)
      @order = Order.new(account_id: @user.id, status: "created")
      if @order.save
        ebooks.each do |book|
          @order.order_items.create(
          ebook_id: book.id
          )
        end
      end
    end

    def handle_zero_total_order
      @order.destroy
      update_user_verification_status
      OpenStruct.new(success?: true, msg:"No items to buy!", code: 200)
    end

    def fetch_tax_rate
      BxBlockPayments::Tax.first&.tax&.to_i || 0 
    end


    def calculate_total_amount_bundle(ebooks)
      ebooks.sum(&:price)
    end

    def calculate_total_with_tax(amount)
      tax_amount = (amount * @tax_rate)/100
      @order.update(total_tax: tax_amount)
      total_amount = amount + tax_amount
      sprintf('%.2f', total_amount)
    end

    def find_ebooks(bundle_management_id)
      bundle = BxBlockBulkUploading::BundleManagement.find(bundle_management_id)

      bundle_ebooks = bundle.ebooks if bundle.present?
      purchased_ebook_ids =BxBlockOrderManagement::Order.joins(:order_items).where(account_id: @user.id,  status: "placed").pluck(:ebook_id).uniq.compact.sort
      deleted_ebook_ids = BxBlockBulkUploading::RemoveBook.where(account_id: @user.id, previously_downloaded_status: true).pluck(:ebook_id)
      books = bundle_ebooks.select do |book|
         if purchased_ebook_ids.include?(book.id)
           deleted_ebook_ids.include?(book.id)
         else
           true
         end
      end

      books
    end

    def update_order_status(order, razorpay_order)
      order.update(razorpay_order_id: razorpay_order&.id, amount: order.total.to_i, tax_charges: @tax_rate)

      order.order_items.each do |item|
        BxBlockBulkUploading::RemoveBook.destroy_by(account_id: @user.id, ebook_id: item.ebook.id, previously_downloaded_status: true)
        BxBlockBulkUploading::RemoveBook.destroy_by(account_id: @user.id, ebook_id: item.ebook.id, previously_downloaded_status: nil)
      end

    end


    def update_user_verification_status
      @order.account.update!(is_verified: true) 
    end

    def generate_transaction_id(order)
      txnid = "txn_#{order.id}_#{Time.now.to_i}"
      order.update(razorpay_order_id: txnid)
      txnid
    end

    def generate_payu_hash(key:, txnid:, amount:, productinfo:, firstname:, email:, udf1:)
      salt = ENV['PAYU_MERCHANT_SALT']
      hash_string = "#{key}|#{txnid}|#{amount}|#{productinfo}|#{firstname}|#{email}|||||||||||#{salt}"

      OpenSSL::Digest::SHA512.hexdigest(hash_string)
    end

    def generate_data_hash(order, current_user)
      txnid = generate_transaction_id(order)
      amount = sprintf('%.2f', order.total.to_s)
      productinfo = "#{order.id}"
      firstname = current_user.first_name
      email = current_user.guardian_email

      hash = generate_payu_hash(
        key: ENV['PAYU_MERCHANT_KEY'],
        txnid: txnid,
        amount: amount,
        productinfo: productinfo,
        firstname: firstname,
        email: email,
        udf1: "#{order.id}"
      )

      {
        key: ENV['PAYU_MERCHANT_KEY'],
        txnid: txnid,
        amount: amount,
        productinfo: productinfo,
        firstname: firstname,
        email: email,
        hash: hash,
        id: order.id,
        surl: "#{ENV['HOST_URL']}/bx_block_payments/payu/success",
        furl: "#{ENV['HOST_URL']}/bx_block_payments/payu/failure"
      }
    end
  end
end
# rubocop:enable Metrics/MethodLength, Metrics/AbcSize
