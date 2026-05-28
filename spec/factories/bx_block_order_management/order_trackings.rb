FactoryBot.define do
	factory :order_tracking, class: "BxBlockOrderManagement::OrderTracking" do
		tracking { create(:tracking) }
		parent { create(:order) }
		parent_type { 'BxBlockOrderManagement::Order' }
	end

	factory :order_item_tracking, class: "BxBlockOrderManagement::OrderTracking" do
		tracking { create(:tracking) }
		parent { create(:order_item) }
		parent_type { 'BxBlockOrderManagement::OrderItem' }
	end
end