class AddShoppingCartOrderIdIntoOrder < ActiveRecord::Migration[6.0]
  def change
  	add_column :order_management_orders, :shopping_cart_order_id, :integer
  end
end
