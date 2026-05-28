# frozen_string_literal: true
module BxBlockPayments
  class PayuController < ApplicationController
    before_action :set_order
    skip_before_action :verify_authenticity_token

    def success
      if @order.present?
       salt = ENV['PAYU_MERCHANT_SALT']
       key = ENV['PAYU_MERCHANT_KEY']
       status = "success"
       email = @order.account.guardian_email
       first_name = @order.account.first_name
       amount = sprintf('%.2f', @order.total.to_s)
       productinfo = @order.id
       txnid = @order.razorpay_order_id
       hash_string = "#{salt}|#{status}|||||||||||#{email}|#{first_name}|#{productinfo}|#{amount}|#{txnid}|#{key}"
       payment_hash = OpenSSL::Digest::SHA512.hexdigest(hash_string)
        if params[:hash] == payment_hash                                                                                                                                                                                          
          @order.update(status: 'placed', payment_method: params[:paymentMode])
          BxBlockInvoice::PdfGeneratorService.new(@order).generate
          delete_cart_items(@order)
          BxBlockBulkUploading::EbookAllotment.where(
            ebook_id: @order.ebooks.ids,student_id:@order.account_id).update_all(status: true, download: true)
          render json: { message: 'Order successfull!', order: @order }, status: :ok
        else 
          render json: { error: 'Invalid hash' }, status: :unprocessable_entity
        end
      else  
        render json: { error: 'oder not found' }, status: :unprocessable_entity
      end
    end

    def failure
      if @order
        @order.update(status: 'failed')
        render json: { message: 'Payment failed. Please try again.', order_status: 'failed' }, status: :ok
      else
        render json: { error: 'Order not found' }, status: :not_found
      end
    end

    private

    #clear he cart after the successfull transaction
    def delete_cart_items(order) 
        shopping_cart_order = BxBlockShoppingCart::Order.find_by(id: order.shopping_cart_order_id)
          if shopping_cart_order.present? && shopping_cart_order.order_items.exists?
            shopping_cart_order.order_items.destroy_all 
            shopping_cart_order.destroy
          end
     end

     # def initiate_payouts(order, payment)
     #  payout_service = BxBlockOrderManagement::PayoutService.new(order, current_user, payment)
     #  payout_service.process_payouts
     # end

    def set_order
      @order = BxBlockOrderManagement::Order.find_by(id: params[:productinfo])
    end
  end
end
