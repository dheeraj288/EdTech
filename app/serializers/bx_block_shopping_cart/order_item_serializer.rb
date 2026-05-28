module BxBlockShoppingCart
  class OrderItemSerializer < BuilderBase::BaseSerializer
    attributes(:price, :quantity, :taxable, :taxable_value, :other_charges)

    attribute :item_details do |object|
      BxBlockShoppingCart::EbookSerializer.new(object.ebook)
    end
    # attribute :bundle do |object|
    #   BxBlockBulkUploading::BundleManagementSerializer.new(object.bundle_management)
    # end
  end
end
