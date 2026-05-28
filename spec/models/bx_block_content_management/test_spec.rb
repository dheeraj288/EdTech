require 'rails_helper'

RSpec.describe BxBlockContentManagement::Test, type: :model do

	let(:test) { create(:test) }

	describe 'validations' do
		it { should validate_presence_of(:headline) }
		it { should validate_presence_of(:description) }
	end

	describe '#name' do
		it 'returns the headline as the name' do
			expect(test.name).to eq(test.headline)
		end
	end
end
