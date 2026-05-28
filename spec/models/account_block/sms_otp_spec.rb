require 'rails_helper'

RSpec.describe AccountBlock::SmsOtp, type: :model do
  let(:valid_phone_number) { '1234567890' }
  let(:invalid_phone_number) { 'abcd' }
  let(:sms_otp) { AccountBlock::SmsOtp.new(full_phone_number: valid_phone_number) }
  
  describe 'validations' do
    

    it 'is not valid with an invalid phone number' do
      sms_otp.full_phone_number = invalid_phone_number
      expect(sms_otp).not_to be_valid
      expect(sms_otp.errors[:full_phone_number]).to include('Invalid or Unrecognized Phone Number')
    end
  end

  describe 'callbacks' do
    it 'calls parse_full_phone_number before validation' do
      allow(sms_otp).to receive(:parse_full_phone_number)
      sms_otp.valid?
      expect(sms_otp).to have_received(:parse_full_phone_number)
    end
  end

  describe '#send_pin_via_sms' do
    it 'sends SMS with the pin' do
      message = "Your Pin Number is #{sms_otp.pin}"
      sms_sender = instance_double('BxBlockSms::SendSms')
      allow(BxBlockSms::SendSms).to receive(:new).and_return(sms_sender)
      allow(sms_sender).to receive(:call)
      
      sms_otp.send_pin_via_sms
      
      expect(BxBlockSms::SendSms).to have_received(:new).with("+#{valid_phone_number}", message)
      expect(sms_sender).to have_received(:call)
    end
  end
end
