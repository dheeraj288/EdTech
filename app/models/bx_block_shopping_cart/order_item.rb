module BxBlockShoppingCart
  class OrderItem < ApplicationRecord
    self.table_name = :shopping_cart_order_items
    belongs_to :order, class_name: "BxBlockShoppingCart::Order", foreign_key: :order_id
    # belongs_to :catalogue, class_name: "BxBlockCatalogue::Catalogue", foreign_key: :catalogue_id
    belongs_to :ebook, class_name: "BxBlockBulkUploading::Ebook", optional: true
    belongs_to :bundle_management, class_name: "BxBlockBulkUploading::BundleManagement", optional: true

    before_save :assign_price_to_order_item
    after_save :update_order_total
    after_destroy :update_order_total

    validate :order_can_be_updated

    def order_can_be_updated
      if ["cancelled", "completed"].include?(order&.status)
        errors.add(:order, "has already been #{order&.status}")
      end
    end

    def assign_price_to_order_item
      self.price = ebook&.price.to_f
    end

    def update_order_total
      order.update(
        total_fees: calculate_total_fees,
        total_items: count_total_items,
        total_tax: calculate_total_tax
      )
    end

    def calculate_total_fees
      order.order_items.select { |item| item.ebook_purchased_status }.map {|item| item.price}.sum
    end

    def count_total_items
      order.order_items.map { |item| item }.count
    end

    def calculate_tax_percentage
      tax_amount = BxBlockPayments::Tax&.last&.tax
      if tax_amount
        tax_amount.to_f / 100
      else
        '0'.to_f
      end
    end

    def calculate_total_tax
      # order.order_items.map { |item| item.quantity * item.taxable_value }.reject(&:blank?).sum
      calculate_total_fees * calculate_tax_percentage
    end
  end
end
