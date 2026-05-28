require 'rails_helper'

RSpec.describe BxBlockOrderManagement::OrderTracking, type: :model do
	let(:order) { build(:order) }

    let(:order_status) do
    	BxBlockOrderManagement::OrderStatus.create(status: 'created')
    end

	describe '#update_state_process' do
		it 'calls StateProcess with order and aasm' do
			state_process = instance_double(BxBlockOrderManagement::StateProcess)
			allow(BxBlockOrderManagement::StateProcess).to receive(:new).with(order, order.aasm).and_return(state_process)
			expect(state_process).to receive(:call)
			order.update_state_process
		end
	end

	describe '#total_price' do
		it 'calculate totol price of order items with discount' do
			order.applied_discount = 10.0
			allow(order.order_items).to receive(:sum).with(:total_price).and_return(100.0)
			expect(order.total_price).to eq(90.0)
		end
	end

	describe '#total_after_shipping_charge' do
      let(:order) { BxBlockOrderManagement::Order.new(total: 450.0) }
	  context 'when applied shipping charge is present' do
		it 'calculates shipping charge and updates total' do
			order.total = 450.0
			order.total_after_shipping_charge

			expect(order.shipping_charge).to eq(50.0)
			expect(order.shipping_discount).to eq(0.0)
			expect(order.total).to eq(500.0)
		end

		it 'applies shipping discount for orders above threshold' do
			order.total = 600.0
			order.total_after_shipping_charge

			expect(order.shipping_charge).to eq(50.0)
			expect(order.shipping_discount).to eq(50.0)
			expect(order.total).to eq(600.0)
		end
	  end

	  context 'when applied shipping charge is not present' do
	  	it 'sets shipping charge and discount to zero' do
            order.total = 0.0
            allow(order).to receive(:shipping_charge).and_return(0.0)
            order.total_after_shipping_charge

	  		expect(order.shipping_charge).to eq(0.0)
	  		expect(order.shipping_discount).to eq(0.0)
	  		expect(order.total).to eq(0.0)
	  	end
	  end
	end

	describe '#total_after_tax_charge' do
		it 'calculates tax charge and updates total' do
			order.total = 100.0
			order.total_after_tax_charge

			expect(order.total_tax).to eq(18.0)
			expect(order.total).to eq(118.0)
		end
	end

	describe '#sub_total_price' do
		it 'calculates the subtotal price of order items' do
			allow(order.order_items).to receive(:sum).with(:total_price).and_return(200.0)
			expect(order.sub_total_price).to eq(200.0)
		end
	end

	describe '#full_order_cancelled?' do
		it 'returns true if all order items are cancelled' do
			cancelled_items = double(count: 2)
			allow(order.order_items).to receive(:cancelled).and_return(cancelled_items)
			allow(order.order_items).to receive(:count).and_return(2)
			expect(order.full_order_cancelled?).to be(true)
		end
	end

	describe '#add_order_number' do
		let(:order) { BxBlockOrderManagement::Order.new(status: 'created') }
		before do
			allow(BxBlockOrderManagement::Order).to receive(:next_order_number).and_return('00000001')
			order.add_order_number
		end

		it 'sets the order_number with prefix and next order number' do
			expect(order.order_number).to eq("OD00000001")
		end
	end

	describe '.next_order_number' do
        before do
        	BxBlockOrderManagement::OrderItem.delete_all
        	BxBlockOrderManagement::Order.delete_all
        end
		context 'when there are no orders' do
			it 'returns the initail order number format incremented by 1' do
				expect(BxBlockOrderManagement::Order.next_order_number).to eq('00000001')
			end
		end

		context 'when there are existing orders' do
			before do
				create(:order, order_number: 'OD00000001', account_id: 1)
			end

			it 'returns the next order number in sequence' do
				expect(BxBlockOrderManagement::Order.next_order_number).to eq('00000002')
			end
		end
	end

	# describe '#set_status' do
	# 	before do
	# 		allow(BxBlockOrderManagement::OrderStatus).to receive(:find_or_create_by).with(status: order.status).and_return(order_status)
	# 		# allow(order).to receive(order_items).and_return([order_item])
	# 	end

	# 	context 'when the status is in OrderStatus::USER_STATUSES and order_status_id has not changed' do
	# 		it 'finds or creates an OrderStatus and updates order_status_id' do
	# 			expect(BxBlockOrderManagement::OrderStatus).to receive(:find_or_create_by).with(status: order.status).and_return(order_status)
	# 			expect(order).to receive(:order_status_id=).with(order_status.id)
	# 			order.set_status
	# 		end
	# 	end
	# end
end