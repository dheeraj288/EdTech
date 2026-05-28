module BxBlockShoppingCart
  class OrderItemsController < ApplicationController
    before_action :get_user
    before_action :find_or_build_order, only: [:create, :destroy, :show]
    before_action :find_order_item, only: [:destroy, :show]

    def index
      @cart_orders = all_orders
      update_ebook_status
      @cart_orders.reload
      render_cart_orders_response
    end

    def create
      existing_item = @order.order_items.find_by(order_items_params)
      purchased_ebook_ids = find_purchased_ebooks
      deleted_ebook_ids = find_deleted_books
      ebook_id = order_items_params["ebook_id"].to_i

      if purchased_ebook_ids.include?(ebook_id)
         status =  deleted_ebook_ids.include?(ebook_id)
         if !status
            render json: {
              purchase: false,
              message: true
            }, status: :ok
            return
         end
      else
         true
      end

      if existing_item
        if params[:type] == 'Buy'
          render_response_success(params[:type], @order_item)
        else
          render_response_error("Item already exists in the order!")
        end
      else
        @order_item = @order.order_items.build(order_items_params)
        if @order_item.save
          render_response_success(params[:type], @order_item)
        else
          render_response_error(@order_item.errors.full_messages)
        end
      end
    end


    def destroy
      render_order_item_deletion_response if @order_item.destroy
    end

    def show
      render_order_item_show_response
    end

    def cart_count
      @total_order_items = total_order_items
      render_order_items_count
    end

    private

    def render_cart_orders_response
      if @cart_orders.present?
        render json: BxBlockShoppingCart::OrderSerializer.new(@cart_orders, serialization_options)
      else
        render json: { message: 'Your cart is empty!' }
      end
    end
    def serialization_options
      { params: { host: request.protocol + request.host_with_port , current_user_id: @customer.id} }
    end

    def render_response_success(type, cart_item)
      if type == 'Buy'
        render json: {
          purchase: true,
          message: "Success",
          cart_id: @order.id,
          cart_count: @order.order_items.count
          }, status: 201
      else
        render json: { cart_item: cart_item, cart_count: @order.order_items.count,  message: 'Item added successfully!' }, status: :created
      end
    end

    def render_response_error(errors)
      render json: { errors: errors }, status: :unprocessable_entity
    end

    def render_order_item_deletion_response
      @order.reload
      render json: { message: "Order item deleted successfully!" }, status: :ok
    end

    def render_order_item_show_response
      if @order_item.present?
        render json: { order_item: OrderItemSerializer.new(@order_item) }, status: :ok
      else
        render json: { message: 'No order item present!' }, status: :not_found
      end
    end

    def render_order_items_count
      render json: {total_order_items: @total_order_items }
    end

    def order_items_params
      params.require(:order_items).permit(:ebook_id, :bundle_management_id)
    end

    def total_order_items
      order = @customer.orders.where.not(status: ["completed", "cancelled"]).first
      order_items = order.order_items if order.present? 
      if order_items
        count = order_items.count
      else
        count = 0
      end
      count
    end

    def get_user
      @customer = AccountBlock::Account.find(@token.id)
      render json: { errors: "Customer is invalid" } and return unless @customer.present?
    end

    def find_or_build_order
      @order = @customer.orders.where.not(status: ["completed", "cancelled"]).first_or_create
    end

    def all_orders
      BxBlockShoppingCart::Order.where(customer_id: @customer.id)
    end

    def find_order_item
      @order_item = @order.order_items.find(params[:id])
    end

    def find_purchased_ebooks
      BxBlockOrderManagement::Order.joins(:order_items).where(account_id: @customer.id, status: "placed").pluck(:ebook_id).uniq.compact
    end

    def find_deleted_books
      BxBlockBulkUploading::RemoveBook.where(account_id: @customer.id, previously_downloaded_status: true).pluck(:ebook_id).compact.sort
    end

    def update_ebook_status
      if @cart_orders.present?

        purchased_ebook_ids = find_purchased_ebooks
        deleted_ebook_ids = find_deleted_books

        @cart_orders.each do |order|

          order.order_items.each do |item|
              ebook_id =  item.ebook.id
              status = if purchased_ebook_ids.include?(ebook_id)
                          deleted_ebook_ids.include?(ebook_id)
                       else
                         true
                       end     
              item.update(ebook_purchased_status: status) if order.status == "completed"             
          end
         order.save
        end
      end
     end

  end
end
