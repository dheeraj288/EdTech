require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::Dimension, type: :model do
  let(:create_shipment) { BxBlockFedexIntegration::CreateShipment.create }
  let(:shipment) {  BxBlockFedexIntegration::Shipment.create!(create_shipment_id: create_shipment.id ) }
  let(:item) { BxBlockFedexIntegration::Item.create!(shipment_id: shipment.id ) } # Assuming Item is already tested and working
  let(:dimension) { described_class.new(item: item, length: 10.0, width: 5.0, height: 3.0) }

  describe 'associations' do
    it { is_expected.to belong_to(:item).class_name('BxBlockFedexIntegration::Item') }
  end
end
