class AddPurchasedStatusToOrderItems < ActiveRecord::Migration[6.0]
  def change
    add_column :shopping_cart_order_items, :ebook_purchased_status, :boolean, default: true, null: false
  end
end
