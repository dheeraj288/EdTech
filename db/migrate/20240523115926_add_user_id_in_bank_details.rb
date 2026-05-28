class AddUserIdInBankDetails < ActiveRecord::Migration[6.0]
  def change
  	add_column :bx_block_knowyourcustomerkycverification2_bank_details, :user_id, :integer
  end
end
