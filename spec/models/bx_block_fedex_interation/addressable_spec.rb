require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::Addressable, type: :model do
  before(:each) do
    @create_shipment = BxBlockFedexIntegration::CreateShipment.create
    @shipment = BxBlockFedexIntegration::Shipment.create!(create_shipment_id: @create_shipment.id )
    @addressable = BxBlockFedexIntegration::Addressable.create!(shipment: @shipment,)
    @arrival_window = BxBlockFedexIntegration::ArrivalWindow.create!(
      begin_at: Time.now,
      end_at: Time.now + 2.hours,addressable: @addressable )
    @coordinate = BxBlockFedexIntegration::Coordinate.create!(
      latitude: 40.7128,
      longitude: -74.0060,
      addressable: @addressable
    )

    # Hardcoded Addressable
  end

  describe 'associations' do
    it 'belongs to a shipment' do
      expect(@addressable.shipment).to eq(@shipment)
    end

    it 'has one arrival_window' do
      expect(@addressable.arrival_window).to eq(@arrival_window)
    end

    it 'has one coordinate' do
      expect(@addressable.coordinate).to eq(@coordinate)
    end

    it 'destroys associated arrival_window when addressable is destroyed' do
      @addressable.destroy
      expect(BxBlockFedexIntegration::ArrivalWindow.exists?(@arrival_window.id)).to be_falsey
    end

    it 'destroys associated coordinate when addressable is destroyed' do
      @addressable.destroy
      expect(BxBlockFedexIntegration::Coordinate.exists?(@coordinate.id)).to be_falsey
    end
  end

  describe 'nested attributes' do
    it 'accepts nested attributes for arrival_window' do
      new_addressable = BxBlockFedexIntegration::Addressable.new(
        shipment: @shipment,
        arrival_window_attributes: { begin_at: Time.now, end_at: Time.now + 3.hours }
      )
      expect(new_addressable.arrival_window).to be_present
    end

    it 'accepts nested attributes for coordinate' do
      new_addressable = BxBlockFedexIntegration::Addressable.new(
        shipment: @shipment,
        coordinate_attributes: { latitude: 34.0522, longitude: -118.2437 }
      )
      expect(new_addressable.coordinate).to be_present
    end
  end
end
