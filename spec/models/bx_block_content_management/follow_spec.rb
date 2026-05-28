require 'rails_helper'

RSpec.describe BxBlockContentManagement::Follow, type: :model do

	describe 'validations' do
		it 'validats uniqueness' do

            BxBlockContentManagement::Follow.create(account_id: 1, content_provider_id: 1)
            duplicate_follow = BxBlockContentManagement::Follow.new(account_id: 1, content_provider_id: 1)
            expect(duplicate_follow).not_to be_valid
            expect(duplicate_follow.errors[:account_id]).to include('content provider with this account is already taken')
        end
	end

	describe 'associations' do
		it { should belong_to(:account).class_name('AccountBlock::Account') }
	end
end