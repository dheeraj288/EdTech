class ChangeDataTypeOfPhoneNumberColumnInBankDetails < ActiveRecord::Migration[6.0]
  def change
  	change_column :bx_block_knowyourcustomerkycverification2_bank_details, :phone_number, :string
  end
end
