require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::ArrivalWindow, type: :model do
  let(:addressable) { create(:addressable) }
  let(:begin_at) { Time.current }
  let(:create_shipment) { BxBlockFedexIntegration::CreateShipment.create }
  let(:shipment) {  BxBlockFedexIntegration::Shipment.create!(create_shipment_id: create_shipment.id ) }
  let(:addressable) { BxBlockFedexIntegration::Addressable.create!(shipment: shipment)}
  let(:arrival_window) { described_class.new(begin_at: begin_at, addressable: addressable) }

  describe 'associations' do
    it { is_expected.to belong_to(:addressable).class_name('BxBlockFedexIntegration::Addressable') }
  end

  describe 'callbacks' do
    it 'sets end_at after initialization' do
      expect(arrival_window.end_at).to eq(begin_at + BxBlockFedexIntegration::ArrivalWindow::END_AT_DAYS.days)
    end
  end
end
