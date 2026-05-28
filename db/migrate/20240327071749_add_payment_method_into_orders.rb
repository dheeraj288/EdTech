class AddPaymentMethodIntoOrders < ActiveRecord::Migration[6.0]
  def change
  	add_column :order_management_orders, :payment_method, :string
  end
end
