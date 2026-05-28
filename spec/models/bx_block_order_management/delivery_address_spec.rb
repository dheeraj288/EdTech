require 'rails_helper'

RSpec.describe BxBlockOrderManagement::DeliveryAddress, type: :model do
  before(:each) do
    # Creating a hardcoded account
    @role_publisher = BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
    @account = FactoryBot.create(:account, role_id: @role_publisher.id, full_phone_number: "8787656545", bank_account_number:"987876765654")
    # Creating a hardcoded delivery address
    @delivery_address = BxBlockOrderManagement::DeliveryAddress.create!(
      account: @account,
      name: "John Doe",
      flat_no: "101A",
      address: "123 Main Street",
      zip_code: "12345",
      phone_number: "123-456-7890",
      address_for: "shipping"
    )
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@delivery_address).to be_valid
    end

    it 'is not valid without a name' do
      @delivery_address.name = nil
      expect(@delivery_address).not_to be_valid
    end

    it 'is not valid without a flat_no' do
      @delivery_address.flat_no = nil
      expect(@delivery_address).not_to be_valid
    end

    it 'is not valid without an address' do
      @delivery_address.address = nil
      expect(@delivery_address).not_to be_valid
    end

    it 'is not valid without a zip_code' do
      @delivery_address.zip_code = nil
      expect(@delivery_address).not_to be_valid
    end

    it 'is not valid without a phone_number' do
      @delivery_address.phone_number = nil
      expect(@delivery_address).not_to be_valid
    end

    it 'is not valid with an incorrectly formatted phone_number' do
      @delivery_address.phone_number = "invalid_phone"
      expect(@delivery_address).not_to be_valid
    end

    it 'is not valid without an address_for' do
      @delivery_address.address_for = nil
      expect(@delivery_address).not_to be_valid
    end

    it 'is not valid with an invalid address_for value' do
      @delivery_address.address_for = "invalid_value"
      expect(@delivery_address).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      expect(@delivery_address.account).to eq(@account)
    end

    it 'has many delivery_address_orders' do
      expect(@delivery_address.delivery_address_orders.count).to eq(0)
    end

    it 'has many orders through delivery_address_orders' do
      expect(@delivery_address.orders.count).to eq(0)
    end
  end

  describe 'scopes' do
    it 'returns all addresses except the one with the given ID for rest_addresses scope' do
      another_address = BxBlockOrderManagement::DeliveryAddress.create!(
        account: @account,
        name: "Jane Doe",
        flat_no: "202B",
        address: "456 Another St",
        zip_code: "54321",
        phone_number: "987-654-3210",
        address_for: "billing_and_shipping"
      )
      
      expect(BxBlockOrderManagement::DeliveryAddress.rest_addresses(@delivery_address.id)).to include(another_address)
      expect(BxBlockOrderManagement::DeliveryAddress.rest_addresses(@delivery_address.id)).not_to include(@delivery_address)
    end

    it 'returns addresses with address_for as billing_and_shipping for billing_and_shipping scope' do
      billing_and_shipping_address = BxBlockOrderManagement::DeliveryAddress.create!(
        account: @account,
        name: "Jane Doe",
        flat_no: "303C",
        address: "789 Yet Another St",
        zip_code: "67890",
        phone_number: "321-654-9870",
        address_for: "billing_and_shipping"
      )

      expect(BxBlockOrderManagement::DeliveryAddress.billing_and_shipping).to include(billing_and_shipping_address)
      expect(BxBlockOrderManagement::DeliveryAddress.billing_and_shipping).not_to include(@delivery_address)
    end

    it 'returns addresses with address_for as shipping or billing_and_shipping for delivery_add scope' do
      expect(BxBlockOrderManagement::DeliveryAddress.delivery_add).to include(@delivery_address)
    end
  end
end
