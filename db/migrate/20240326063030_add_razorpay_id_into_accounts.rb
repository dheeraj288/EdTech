class AddRazorpayIdIntoAccounts < ActiveRecord::Migration[6.0]
  def change
  	add_column :accounts, :razorpay_id, :integer
  end
end
