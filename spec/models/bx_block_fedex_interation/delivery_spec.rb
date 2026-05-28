require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::Delivery, type: :model do
  let(:create_shipment) { BxBlockFedexIntegration::CreateShipment.create }
  let(:shipment) {  BxBlockFedexIntegration::Shipment.create!(create_shipment_id: create_shipment.id ) }
  let(:delivery) { described_class.new(shipment_id: shipment.id, address: "123 Street", city: "Test City", country: "Test Country", email: "test@example.com", name: "Test Name", phone: "1234567890") }

  describe 'associations' do
    it { is_expected.to belong_to(:shipment).class_name('BxBlockFedexIntegration::Shipment') }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(delivery).to be_valid
    end

    it 'is not valid without a shipment_id' do
      delivery.shipment_id = nil
      expect(delivery).not_to be_valid
    end
  end
end
