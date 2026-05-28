require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::Item, type: :model do
  let(:create_shipment) { BxBlockFedexIntegration::CreateShipment.create }
  let(:shipment) {  BxBlockFedexIntegration::Shipment.create!(create_shipment_id: create_shipment.id ) }
  let(:dimension_attributes) { { length: 10.0, width: 5.0, height: 3.0 } }
  let(:item) { described_class.new(shipment_id: shipment.id, item_type: 'BOX', dimension_attributes: dimension_attributes) }

  describe 'associations' do
    it { is_expected.to have_one(:dimension).class_name('BxBlockFedexIntegration::Dimension').dependent(:destroy) }
  end

  describe 'validations' do
    it 'is not valid without a shipment' do
      item.shipment = nil
      expect(item).not_to be_valid
    end
  end

  describe 'nested attributes' do
    it 'accepts nested attributes for dimension' do
      expect(item.dimension).to be_a(BxBlockFedexIntegration::Dimension)
      expect(item.dimension.length).to eq(10.0)
      expect(item.dimension.width).to eq(5.0)
      expect(item.dimension.height).to eq(3.0)
    end
  end
end
