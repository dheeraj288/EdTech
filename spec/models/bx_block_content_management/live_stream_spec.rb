require 'rails_helper'

RSpec.describe BxBlockContentManagement::LiveStream, type: :model do

	let(:live_stream) { create(:live_stream) }

	describe 'validations' do
		it { should validate_presence_of(:headline) }
	end

	describe '#name' do
		it 'returns the headline as the name' do
			expect(live_stream.name).to eq(live_stream.headline)
		end
	end
end
