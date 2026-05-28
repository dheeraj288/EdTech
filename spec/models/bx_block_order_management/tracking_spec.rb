require 'rails_helper'

RSpec.describe BxBlockOrderManagement::Tracking, type: :model do
	describe 'associations' do

		it 'has many orders through order_trackings with correct source type' do
			association = described_class.reflect_on_association(:orders)
			expect(association).to be_a(ActiveRecord::Reflection::ThroughReflection)
			expect(association.options[:source]).to eq(:parent)
			expect(association.options[:source_type]).to eq('Order')
			expect(association.through_reflection.name).to eq(:order_trackings)
		end

		it 'has many order_items through order_trackings with correct source type' do
			association = described_class.reflect_on_association(:order_items)
			expect(association).to be_a(ActiveRecord::Reflection::ThroughReflection)
			expect(association.options[:source]).to eq(:parent)
			expect(association.options[:source_type]).to eq('OrderItem')
			expect(association.through_reflection.name).to eq(:order_trackings)
		end

		it { should have_many(:order_trackings).dependent(:destroy) }
	end

	describe 'callbacks' do
		let(:tracking) { build(:tracking) }

		it 'adds tracking_number before creation' do
			tracking.save
			expect(tracking.tracking_number).to start_with('TR')
	    end

	end

	describe '#next_tracking_number' do
		it 'returns the correct next tracking number if no tracking recors exist' do
			allow(BxBlockOrderManagement::Tracking).to receive(:count).and_return(0)
			expect(BxBlockOrderManagement::Tracking.next_tracking_number).to eq('00000001')
		end

		it 'returns the correct next tracking number based on last tracking records' do
			create(:tracking, tracking_number: 'TR00000001')
			expect(BxBlockOrderManagement::Tracking.next_tracking_number).to eq('00000002')
		end
	end
end