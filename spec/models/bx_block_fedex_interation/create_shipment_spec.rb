require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::CreateShipment, type: :model do
  let(:create_shipment) { described_class.new }

  describe 'associations' do
    it { is_expected.to have_many(:shipments).class_name('BxBlockFedexIntegration::Shipment').dependent(:destroy) }
  end

  describe 'nested attributes' do
    it 'accepts nested attributes for shipments' do
      expect(create_shipment).to accept_nested_attributes_for(:shipments)
    end
  end

  describe 'callbacks' do
    context 'after initialize' do
      it 'sets default values for requested_by and shipper_id in development or test environment' do
        allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new('development'))
        shipment = described_class.new
        expect(shipment.requested_by).to eq('Profile_67ff1b39-37f0-4f6c-aac7-71cf844b331a')
        expect(shipment.shipper_id).to eq('Profile_67ff1b39-37f0-4f6c-aac7-71cf844b331a')
      end

      it 'sets default values for requested_by and shipper_id in production environment' do
        allow(Rails).to receive(:env).and_return(ActiveSupport::StringInquirer.new('production'))
        allow(ENV).to receive(:[]).with('_525K_PROFILE_ID').and_return('ProductionProfileID')
        shipment = described_class.new
        expect(shipment.requested_by).to eq('ProductionProfileID')
        expect(shipment.shipper_id).to eq('ProductionProfileID')
      end
    end
  end

  describe 'validations' do
    it 'is valid with default values set' do
      expect(create_shipment).to be_valid
    end
  end
end
