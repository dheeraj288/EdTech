class AddFundAccountIdToBankDetail < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_knowyourcustomerkycverification2_bank_details, :fund_account_id, :string
  end
end
