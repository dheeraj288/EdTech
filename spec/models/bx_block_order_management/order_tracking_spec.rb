require 'rails_helper'

RSpec.describe BxBlockOrderManagement::OrderTracking, type: :model do
	let(:order) do
		BxBlockOrderManagement::Order.create(order_number: '12345', amount: 10, account_id: 1, status: 'created')
	end

	let(:order_item) do
		BxBlockOrderManagement::OrderItem.create(order_management_order_id: '12345', quantity: 2, total_price: 100)
	end

	let(:tracking) do
		BxBlockOrderManagement::Tracking.create(status: 'shipped', tracking_number: 'TRACK123')
	end

	let(:user) do
		User.create(email: 'testuser@example.com')
	end

	it { should belong_to(:parent) }
	it { should belong_to(:tracking) }

	describe 'scopes' do
		let!(:order_tracking) do
		    BxBlockOrderManagement::OrderTracking.create(parent_type: order.class.name.to_s, parent_id: order.id, tracking_id: tracking.id)
		end

		let!(:order_item_tracking) do
		    BxBlockOrderManagement::OrderTracking.create(parent: order_item, tracking: tracking)
		end

	    it 'returns paraent orders' do
		   	expect(BxBlockOrderManagement::OrderTracking.parent_orders.to_a).to eq([])
		   	expect(BxBlockOrderManagement::OrderTracking.parent_orders).not_to include(order_item_tracking)
	    end

		it 'returns paraent order items' do
			expect(BxBlockOrderManagement::OrderTracking.parent_order_items).to eq([])
			expect(BxBlockOrderManagement::OrderTracking.parent_order_items).not_to include(order_tracking)
		end
    end

	describe 'PublicActivity tracking' do

		it 'tracks activity when new record is created' do
			expect {
				BxBlockOrderManagement::OrderTracking.create(tracking: tracking, parent: order) }.to change(PublicActivity::Activity, :count).by(3)
		end
	end
end
