require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::Shipment, type: :model do
  let(:create_shipment) { BxBlockFedexIntegration::CreateShipment.create! }
  let(:shipment) { described_class.new(create_shipment_id: create_shipment.id) }

  describe 'associations' do
    it { should belong_to(:create_shipment).class_name('BxBlockFedexIntegration::CreateShipment') }
    it { should have_one(:cod_value).class_name('BxBlockFedexIntegration::CodValue').dependent(:destroy) }
    it { should have_one(:shipment_value).class_name('BxBlockFedexIntegration::ShipmentValue').dependent(:destroy) }
    it { should have_one(:delivery).class_name('BxBlockFedexIntegration::Delivery').dependent(:destroy) }
    it { should have_one(:pickup).class_name('BxBlockFedexIntegration::Pickup').dependent(:destroy) }
    it { should have_many(:items).class_name('BxBlockFedexIntegration::Item').dependent(:destroy) }
  end

  describe 'nested attributes' do
    it { should accept_nested_attributes_for(:cod_value) }
    it { should accept_nested_attributes_for(:shipment_value) }
    it { should accept_nested_attributes_for(:delivery) }
    it { should accept_nested_attributes_for(:pickup) }
    it { should accept_nested_attributes_for(:items) }
  end

  describe '#set_ref_id' do
    it 'sets a unique ref_id after initialization' do
      allow(SecureRandom).to receive(:hex).and_return('1234567890abcdef')
      shipment.run_callbacks(:initialize)
      expect(shipment.ref_id).to eq('shipment-1234567890abcdef')
    end

    it 'ensures the ref_id is unique' do
      existing_shipment = described_class.create!(create_shipment: create_shipment, ref_id: 'shipment-1234567890abcdef')
      allow(SecureRandom).to receive(:hex).and_return('1234567890abcdef', 'fedcba0987654321')
      shipment.run_callbacks(:initialize)
      expect(shipment.ref_id).to eq('shipment-fedcba0987654321')
    end
  end
end
