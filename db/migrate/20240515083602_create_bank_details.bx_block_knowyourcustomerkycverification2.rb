class CreateBankDetails < ActiveRecord::Migration[6.0]
  def change
    create_table :bx_block_knowyourcustomerkycverification2_bank_details do |t|
      t.string :account_number
      t.string :confirm_account_number
      t.string :account_holder_name
      t.string :ifsc_code
      t.string :pan_number
      t.integer :phone_number
      t.string :email
      t.timestamps
    end
  end
end
