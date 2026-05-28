require 'rails_helper'

RSpec.describe AccountBlock::SocialAccount, type: :model do
  let(:valid_email) { 'test@example.com' }
  let(:invalid_email) { 'invalid-email' }
  let(:unique_auth_id) { 'unique_auth_id_123' }
  let(:social_account) { AccountBlock::SocialAccount.new(email: valid_email, unique_auth_id: unique_auth_id) }

  describe 'validations' do
    it 'is not valid without an email' do
      social_account.email = nil
      expect(social_account).not_to be_valid
      expect(social_account.errors[:email]).to include("can't be blank")
    end

    it 'is not valid without a unique_auth_id' do
      social_account.unique_auth_id = nil
      expect(social_account).not_to be_valid
      expect(social_account.errors[:unique_auth_id]).to include("can't be blank")
    end
  end

  describe 'callbacks' do
    it 'sets activated to true after validation' do
      social_account.valid?
      expect(social_account.activated).to be(true)
    end
  end
end
