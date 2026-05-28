require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::Coordinate, type: :model do
  let(:create_shipment) { BxBlockFedexIntegration::CreateShipment.create }
  let(:shipment) {  BxBlockFedexIntegration::Shipment.create!(create_shipment_id: create_shipment.id ) }
  let(:addressable) { BxBlockFedexIntegration::Addressable.create!(shipment: shipment)}
  let(:coordinate) { BxBlockFedexIntegration::Coordinate.new(latitude: '22.5726', longitude: '88.3639', addressable: addressable) }

  describe 'associations' do
    it { is_expected.to belong_to(:addressable).class_name('BxBlockFedexIntegration::Addressable') }
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(coordinate).to be_valid
    end

    it 'is not valid without an addressable' do
      coordinate.addressable = nil
      expect(coordinate).to_not be_valid
    end
  end
end
