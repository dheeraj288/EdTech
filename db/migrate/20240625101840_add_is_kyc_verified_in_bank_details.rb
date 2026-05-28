class AddIsKycVerifiedInBankDetails < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_knowyourcustomerkycverification2_bank_details, :is_kyc_verified, :boolean, default: false
  end
end
