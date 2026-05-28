require 'rails_helper'

RSpec.describe BxBlockContentManagement::Bookmark, type: :model do

	describe 'validations' do
		let(:audio) { build(:bookmark) }

		it 'should validate presence of account id' do
			bookmark = BxBlockContentManagement::Bookmark.new
			expect(bookmark).not_to be_valid
		end
	end

	describe 'associations' do
		it { should belong_to(:account).class_name('AccountBlock::Account') }
		it { should  belong_to(:content).class_name('BxBlockContentManagement::Content') }
	end
end
