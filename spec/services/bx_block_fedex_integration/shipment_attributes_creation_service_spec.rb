require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::ShipmentAttributesCreation, type: :service do
  let(:account) { double('Account', first_name: 'John', last_name: 'Doe', email: 'john.doe@example.com', phone_number: '1234567890') }
  let(:order_item_double) { double('OrderItem', catalogue_id: 1, quantity: 2) }
  let(:order_items_relation) { double('OrderItemsRelation') }
  let(:catalogue_double) { double('Catalogue', id: 1, weight: 10.0) }
  let(:delivery_address) { double('DeliveryAddress', address: '123 Street', city: 'New York', country: 'USA', latitude: '40.712776', longitude: '-74.005974') }
  let(:order) { double('Order', account: account, source: 'online', total: 100.0, order_items: order_items_relation, delivery_addresses: double(delivery_add: [delivery_address])) }
  let(:hyperpay) { { 'data' => { 'currency' => 'USD' } } }

  subject { described_class.new(order, hyperpay) }

  before do
    allow(order_items_relation).to receive(:pluck).with(:catalogue_id).and_return([1])

    allow(order_items_relation).to receive(:group).with('order_items.id').and_return([order_item_double])
    allow(order_items_relation).to receive(:sum).and_return(2)

    catalogue_relation_double = double('CatalogueRelation')
    allow(BxBlockCatalogue::Catalogue).to receive(:joins).and_return(catalogue_relation_double)
    allow(catalogue_relation_double).to receive(:where).and_return(catalogue_relation_double)
    allow(catalogue_relation_double).to receive(:group).and_return(catalogue_relation_double)
    allow(catalogue_relation_double).to receive(:sum) do |&block|
      if block
        block.call(catalogue_double)
      else
        0
      end
    end
    allow(catalogue_double).to receive(:weight).and_return(10.0)
  end

  describe '#call' do
    it 'returns a shipment attributes hash' do
      shipment_attributes = subject.call
      expect(shipment_attributes[:shipments_attributes].first[:full_truck]).to be false
      expect(shipment_attributes[:shipments_attributes].first[:load_description]).to eq 'Dummy load description'

      expect(shipment_attributes[:shipments_attributes].first[:cod_value_attributes][:amount]).to be_nil
      expect(shipment_attributes[:shipments_attributes].first[:cod_value_attributes][:currency]).to eq 'USD'

      expect(shipment_attributes[:shipments_attributes].first[:shipment_value_attributes][:amount]).to eq 100.0
      expect(shipment_attributes[:shipments_attributes].first[:shipment_value_attributes][:currency]).to eq 'USD'

      expect(shipment_attributes[:shipments_attributes].first[:delivery_attributes][:address]).to eq '123 Street'
      expect(shipment_attributes[:shipments_attributes].first[:delivery_attributes][:city]).to eq 'New York'
      expect(shipment_attributes[:shipments_attributes].first[:delivery_attributes][:country]).to eq 'USA'
      expect(shipment_attributes[:shipments_attributes].first[:delivery_attributes][:email]).to eq 'john.doe@example.com'
      expect(shipment_attributes[:shipments_attributes].first[:delivery_attributes][:name]).to eq 'John Doe'
      expect(shipment_attributes[:shipments_attributes].first[:delivery_attributes][:phone]).to eq '1234567890'
    end

    it 'calculates total weight' do
      expect(subject.total_weight).to eq 10.0
    end

    it 'calculates order quantity' do
      expect(subject.order_quantity).to eq 2
    end
  end
end