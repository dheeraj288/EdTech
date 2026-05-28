require 'rails_helper'

RSpec.describe BxBlockInvoice::BillToAddress, type: :model do
  before(:each) do
    @bill_to_address = BxBlockInvoice::BillToAddress.create!(
      name: "John Doe",
      company_name: "Tech Corp",
      address: "123 Main St",
      city: "New York",
      zip_code: "10001",
      phone_number: "123-456-7890",
      email: "johndoe@example.com"
    )
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@bill_to_address).to be_valid
    end
  end
end
