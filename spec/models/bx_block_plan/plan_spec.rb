require 'rails_helper'

RSpec.describe BxBlockPlan::Plan, type: :model do
	before do
		3.times { create(:plan) }
	end

	context 'validations' do
		it 'does not allow more than three plan to be created' do
			plan = build(:plan)
			expect(plan).not_to be_valid
			expect(plan.errors[:base]).to include("You can't create more than three plans.")
		end
	end
end