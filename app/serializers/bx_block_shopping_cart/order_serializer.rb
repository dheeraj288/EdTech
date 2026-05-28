module BxBlockShoppingCart
  class OrderSerializer < BuilderBase::BaseSerializer
    attributes(:cart_id,:total_fees, :total_items, :total_tax, :tax_value)

    attribute :cart_id do |object|
      object.id
    end

    attribute :tax_value do |object|
      BxBlockPayments::Tax&.last&.tax
    end

    attribute :cart_count do |object|
      object.order_items.count
    end

    attribute :total_with_tax do |object|
      object.total_tax + object.total_fees
    end

    attribute :order_items do |object, params|

     object.order_items.order(created_at: :desc).map do |order_item|
      assigned_book = BxBlockBulkUploading::EbookAllotment.where(student_id: params[:current_user_id], ebook_id: order_item.ebook.id).first
        {
          id: order_item.id,
          ebook_id: order_item.ebook.id,
          title: order_item.ebook.title,
          author: order_item.ebook.author,
          price: order_item.ebook.price,
          class: order_item.ebook.school_class_id,
          assigned: assigned_book.present?,
          ebook_purchased_status: order_item.ebook_purchased_status,
          image_url: order_item.ebook.images.attached? ? params[:host] + Rails.application.routes.url_helpers.rails_blob_url(order_item.ebook.images.first, only_path: true) : nil
        }
      end
    end

    class << self
      def order_services_for order
        order.sub_categories.pluck(:name)
      end
    end
  end
end
