require 'rails_helper'

RSpec.describe AccountBlock::PhoneValidation do
  let(:valid_phone) { '+911234567890' }
  let(:invalid_phone) { 'invalid_phone' }

  before do
    Phonelib.default_country = "INDIA"
  end

  context 'when phone number is valid' do
    it 'does not add any errors' do
      phone_validation = AccountBlock::PhoneValidation.new(valid_phone)
      phone_validation.validate
      expect(phone_validation.errors).to be_empty
    end
  end

  context 'when phone number is invalid' do
    it 'adds an error for invalid phone number' do
      phone_validation = AccountBlock::PhoneValidation.new(invalid_phone)
      phone_validation.validate
      expect(phone_validation.errors[:phone_number]).to include('is not valid')
    end
  end
end