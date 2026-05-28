# frozen_string_literal: true

module BxBlockOrderManagement
  class OrdersController < BxBlockOrderManagement::ApplicationController
    # before_action :check_order_item, only: %i[show destroy]
    before_action :validate_json_web_token, :current_user
    before_action :check_order,
      only: %i[update_payment_source update_order_status update_custom_label edit_custom_label add_address_to_order
        apply_coupon add_order_items remove_order_items]
    before_action :address, only: [:add_address_to_order]

    def index
      @orders  = BxBlockOrderManagement::Order.includes(order_items: [:ebook, :bundle_management]).where(account_id: @current_user.id).order(created_at: :desc)
      if  @orders.present? 
        orders = @orders.map do |order|
          serialize_order(order)
        end
        
        render json:  orders, status: :ok
      else
        render json: { message: 'No order record found.' }, status: :not_found
      end
    end

    def create
      #normal bundle flag
      type = params[:type] || "normal"
      if params[:shopping_cart_order_id].present? || params[:bundle_management_id].present?
        @res = AddProduct.new(params, @current_user, type).call
        # update_cart_total(@res.data) if @res.success?
        if @res.success? && @res.data
          render json: @res.data, status: :ok
        else
          render json: {errors: @res.msg}, status: @res.code
        end
      else
        render json: {msg: "ebook must be define"}, status: 422
      end
    end

    def show
      @order = Order.find_by(account_id:@current_user.id, id: params[:id])
      if @order.present?
        order = serialize_order(@order)
          
        render json: order, status: :ok
      else
        render json: {message: "Order ID does not exist (or) Order Id does not belong to the current user"}, status: 404
      end
    end

    def serialize_order(order)
      {
            id: order.id,
            created_at: order.created_at,
            status: order.status,
            amount: order.total,
            tax_percentage: order.tax_charges,
            tax_value: order.total_tax,
            sub_total: order.total-(order.total_tax || 0),
            invoice_pdf: if order.invoice_pdf.attached?
                          request.host_with_port + Rails.application.routes.url_helpers.rails_blob_path(order.invoice_pdf,only_path: true)
                        else
                          ""
                        end,

            payment_method: order.payment_method,
            order_date: order.order_date,
            razorpay_order_id: order.razorpay_order_id,
            invoice_number: order.order_number,
            order_items: order.order_items.map do |item| 

              item_details = {
                id: item.id
              }

              if item.ebook.present?
                item_details[:data] = {
                  title: item.ebook.title,
                  price: item.ebook.price,
                  type: "single",
                  image_urls: item.ebook.images.map do |image|
                      request.host_with_port + Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true)
                    end
                }
              elsif item.bundle_management.present?
                item_details[:data] = {
                  title: item.bundle_management.title,
                  price: item.bundle_management.total_pricing,
                  type: "bundle",
                  image_urls: if item.bundle_management.cover_images.attached?
                                image_urls = item.bundle_management.cover_images.map do |image|
                                  request.host_with_port + Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true)
                                end
                                image_urls.join(', ') 
                              else
                                ''
                              end
                }
              end
                
              item_details

            end
          }
      end
  

    def add_order_items
      err = validate_order_items(order_item_params)
      
      if order_status_valid? && err.empty?
        create_order_items
      else
        render_error_message(err)
      end
    end

    private

    def validate_order_items(params)
      errors = []

      params.each do |key, value|
        case key
        when "ebook_id"
          validate_ebook(value, errors)
        when "bundle_management_id"
          validate_bundle_management(value, errors)
        else
          render json: {message: "Items are not found"}, status: 404
        end
      end

      errors.uniq
    end

    def validate_ebook(value, errors)
      if value.present?
        ebook = BxBlockBulkUploading::Ebook.find_by(id: value)
        errors << "ebook does not exist" unless ebook.present?
      else
        errors << "ebook must be defined"
      end
    end

    def validate_bundle_management(value, errors)
      if value.present?
        bundle_management = BxBlockBulkUploading::BundleManagement.find_by(id: value)
        errors << "bundle does not exist" unless bundle_management.present?
      else
        errors << "bundle must be defined"
      end
    end

    def order_status_valid?
      @order.status == "in_cart" || @order.status == "created"
    end

    def create_order_items
      @order.order_items.create!(order_item_params)
      render json: OrderSerializer.new(@order, serializable_options), status: 200
    end

    def render_error_message(err)
      if order_status_valid?
        render json: { message: err }, status: 422
      else
        render json: { message: "Order is not in_cart or created" }, status: 422
      end
    end

    def check_order
      @order = Order.find_by(account_id: @current_user.id, id: params[:order_id])
      unless @order
        render json: {message: "Order ID does not exist (or) Order Id does not belongs to current user"},
          status: 404
      end
    end

    def serializable_options
      {params: {host: request.protocol + request.host_with_port, current_user: @current_user}}
    end

    def order_item_params
      # params.permit(order_items: %i[ebook_id bundle_management_id order_id]).require(:order_items)
      params.require(:order_items).permit(:ebook_id, :bundle_management_id  )
    end
  end
end

# rubocop:enable Metrics/MethodLength, Metrics/AbcSize, Metrics/ClassLength, Layout/LineLength, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
