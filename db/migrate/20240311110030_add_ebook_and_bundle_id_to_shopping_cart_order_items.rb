class AddEbookAndBundleIdToShoppingCartOrderItems < ActiveRecord::Migration[6.0]
  def change
  	add_column :shopping_cart_order_items, :ebook_id, :integer
  	add_column :shopping_cart_order_items, :bundle_management_id, :integer
  end
end
