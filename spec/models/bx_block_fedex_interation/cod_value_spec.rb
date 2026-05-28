require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::CodValue, type: :model do
  let(:create_shipment) { BxBlockFedexIntegration::CreateShipment.create }
  let(:shipment) {  BxBlockFedexIntegration::Shipment.create!(create_shipment_id: create_shipment.id ) }
  let(:cod_value) { BxBlockFedexIntegration::CodValue.new(shipment: shipment, amount: 100.50, currency: 'RS') }

  describe 'associations' do
    it { is_expected.to belong_to(:shipment).class_name('BxBlockFedexIntegration::Shipment') }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(cod_value).to be_valid
    end

    it 'is not valid without a shipment' do
      cod_value.shipment = nil
      expect(cod_value).to_not be_valid
    end
  end
end
