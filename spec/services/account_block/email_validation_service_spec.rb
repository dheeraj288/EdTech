require 'rails_helper'

RSpec.describe AccountBlock::EmailValidation do
  describe 'validations' do
    let(:valid_email) { 'example@test.com' }
    let(:invalid_email) { 'invalidemail.com' }
    let(:empty_email) { '' }
    context 'with valid email format' do
      it 'validates the email successfully' do
        email_validation = described_class.new(valid_email)
        expect(email_validation).to be_valid
      end
    end

    context 'with invalid email format' do
      it 'fails the validation' do
        email_validation = described_class.new(invalid_email)
        expect(email_validation).not_to be_valid
      end
    end

    context 'with empty email' do
      it 'fails the validation' do
        email_validation = described_class.new(empty_email)
        expect(email_validation).not_to be_valid
      end
    end
  end

  describe '.regex' do
    it 'returns the correct regex pattern' do
      expect(described_class.regex).to eq(/[^@]+@\S+[.]\S+/)
    end
  end

  describe '.regex_string' do
    it 'returns the regex as a string' do
      expect(described_class.regex_string).to eq('[^@]+@\\S+[.]\\S+')
    end
  end
end