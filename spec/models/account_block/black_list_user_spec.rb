require 'rails_helper'

RSpec.describe AccountBlock::BlackListUser, type: :model do
  let(:role) do
  	BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
  end

  let(:account) do
    AccountBlock::Account.new(
      id: 1,
      full_phone_number: '+1234567890',
      email: 'test@example.com',
      user_type: "student",
      role_id: role.id
    )
  end

  let(:black_list_user) do
    AccountBlock::BlackListUser.new(
      account_id: account.id
    )
  end

  describe 'validations' do
    it 'is valid with a valid account_id' do
      expect(black_list_user).to be_valid
    end

    it 'is not valid without an account_id' do
      black_list_user.account_id = nil
      expect(black_list_user).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      expect(black_list_user).to respond_to(:account)
    end
  end

  describe '#user_mobile_number' do
    it 'returns the account phone number' do
      allow(black_list_user).to receive(:account).and_return(account)
      expect(black_list_user.user_mobile_number).to eq('+1234567890')
    end
  end

  describe '#user_email' do
    it 'returns the account email' do
      allow(black_list_user).to receive(:account).and_return(account)
      expect(black_list_user.user_email).to eq('test@example.com')
    end
  end

  describe '#user_type' do
    it 'returns the account user type' do
      allow(black_list_user).to receive(:account).and_return(account)
      expect(account.user_type).to eq("student")
    end
  end
end