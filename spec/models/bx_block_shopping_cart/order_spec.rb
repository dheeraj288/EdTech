require 'rails_helper'

RSpec.describe BxBlockShoppingCart::Order, type: :model do

	describe 'check_order_status' do
		it 'adds an error when trying to update completed orders' do
			order = BxBlockShoppingCart::Order.create!(customer_id: 1, status: 'scheduled')
			order.update(status: 'completed')
            order.update(status: 'scheduled')
			expect(order.errors[:invalid_request]).to include("Your order is finished, you can not update it now")
		end
	end

end