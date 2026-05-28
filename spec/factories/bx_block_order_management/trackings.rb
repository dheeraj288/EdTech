FactoryBot.define do
	factory :tracking, class: "BxBlockOrderManagement::Tracking" do
		tracking_number { FFaker::Number.number(digits: 10) }
		status { ["pending, delivered"].sample }
	end
end