require 'rails_helper'

RSpec.describe AccountBlock::EmailAccount, type: :model do
  let(:role) do
  	BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
  end# Assuming there's a Role model
  let(:valid_attributes) do
    {
      email: 'test@example.com',
      first_name: 'John',
      full_phone_number: '1234567890',
      role: role
    }
  end

  let(:email_account) { AccountBlock::EmailAccount.new(valid_attributes) }

  describe 'validations' do
    it 'is not valid without an email' do
      email_account.email = nil
      expect(email_account).not_to be_valid
      expect(email_account.errors[:email]).to include("can't be blank")
    end

    it 'is not valid without a first name' do
      email_account.first_name = nil
      expect(email_account).not_to be_valid
      expect(email_account.errors[:first_name]).to include("can't be blank")
    end

    it 'is not valid without a full phone number' do
      email_account.full_phone_number = nil
      expect(email_account).not_to be_valid
      expect(email_account.errors[:full_phone_number]).to include("can't be blank")
    end

    it 'is not valid without a role' do
      email_account.role = nil
      expect(email_account).not_to be_valid
      expect(email_account.errors[:role]).to include("must exist")
    end
  end
end
