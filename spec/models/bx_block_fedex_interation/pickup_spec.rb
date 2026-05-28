require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::Pickup, type: :model do
  let(:shipment) { BxBlockFedexIntegration::Shipment.create! } # Assuming Shipment is already tested and working
  let(:pickup) do
    described_class.new(
      shipment: shipment,
      address: '123 Main St',
      city: 'Sample City',
      country: 'Sample Country',
      email: 'test@example.com',
      name: 'Test Name',
      phone: '1234567890',
      instructions: 'Leave at the front door'
    )
  end

  describe 'inheritance' do
    it 'inherits from Addressable' do
      expect(described_class < BxBlockFedexIntegration::Addressable).to be true
    end
  end
end
