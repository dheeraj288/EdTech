class AddSchoolIdToOrders < ActiveRecord::Migration[6.0]
  def change
    add_column :order_management_orders, :school_id, :integer
  end
end
