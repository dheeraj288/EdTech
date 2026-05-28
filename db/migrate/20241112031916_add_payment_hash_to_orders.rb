class AddPaymentHashToOrders < ActiveRecord::Migration[6.0]
  def change
    add_column :order_management_orders, :payment_hash, :string
  end
end
