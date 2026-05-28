class AddIsVerifiedIntoAccounts < ActiveRecord::Migration[6.0]
  def change
  	add_column :accounts, :is_verified, :boolean, default: false
  end
end
