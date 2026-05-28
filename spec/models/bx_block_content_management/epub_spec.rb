require 'rails_helper'

RSpec.describe BxBlockContentManagement::Epub, type: :model do
	let(:epub) { create(:epub) }
    # let(:pdf) { build(:pdf) }
	# let!(:epub) do
    # 	BxBlockContentManagement::Epub.create!(headline: 'Test Headline', content: 'Test Content')
    # end

	it 'should validate presence of heading' do
		epub = BxBlockContentManagement::Epub.new
		expect(epub).not_to be_valid
	end

	describe '#name' do
		it 'returns the headline as the name' do
			expect(epub.name).to eq(epub.heading)
		end
	end
end