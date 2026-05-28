require 'rails_helper'

RSpec.describe AccountBlock::SmsAccount, type: :model do
  
   let(:role) { BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')}
  let(:valid_attributes) do
    {
      full_phone_number: '1234567890', 
      first_name: 'Test',              
      role: role
    }
  end

  let(:sms_account) { AccountBlock::SmsAccount.new(valid_attributes) }

  describe 'validations' do
    it 'is not valid without a full phone number' do
      sms_account.full_phone_number = nil
      expect(sms_account).not_to be_valid
      expect(sms_account.errors[:full_phone_number]).to include("can't be blank")
    end

    it 'is not valid with a non-unique full phone number' do
     AccountBlock::SmsAccount.create!(full_phone_number: '1234567890', first_name: 'Test', email: 'test@example.com', publication_house_name: "#{rand(1000)}_#{FFaker::Name.last_name}_#{rand(1010)}", role: role, teacher_unique_id:rand(100..9999))
      expect(sms_account).not_to be_valid
      expect(sms_account.errors[:full_phone_number]).to include("has already been taken")
    end
  end
end

