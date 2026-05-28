require 'rails_helper'

RSpec.describe AccountBlock::EmailOtp, type: :model do
  let(:valid_attributes) do
    {
      email: 'test@example.com'
    }
  end

  let(:email_otp) { AccountBlock::EmailOtp.new(valid_attributes) }

  describe 'validations' do
    it 'is valid with a valid email' do
      expect(email_otp).to be_valid
    end

    it 'is not valid without an email' do
      email_otp.email = nil
      expect(email_otp).not_to be_valid
      expect(email_otp.errors[:email]).to include("can't be blank")
    end

    it 'is not valid with an invalid email format' do
      email_otp.email = 'invalid_email'
      expect(email_otp).not_to be_valid
      expect(email_otp.errors[:full_phone_number]).to include("Invalid email format")
    end
  end

  describe 'callbacks' do
    it 'generates a pin and sets valid_until before creation' do
      email_otp.save
      expect(email_otp.pin).to be_present
      expect(email_otp.valid_until).to be_present
      expect(email_otp.valid_until).to be_within(1.second).of(Time.current + 5.minutes)
    end
  end
end
