require 'rails_helper'

RSpec.describe AccountBlock::PasswordValidation do
  let(:valid_password) { 'ValidP@ssword1' }
  let(:invalid_password_no_uppercase) { 'invalidp@ssword1' }
  let(:invalid_password_no_special_char) { 'InvalidPassword1' }
  let(:invalid_password_no_digit) { 'InvalidP@ssword' }
  let(:invalid_password_no_lowercase) { 'INVALIDP@SSWORD1' }
  let(:invalid_password_too_short) { 'A@1a' }

  describe '#initialize' do
    it 'initializes with a password' do
      validation = AccountBlock::PasswordValidation.new(valid_password)
      expect(validation.password).to eq(valid_password)
    end
  end

  describe 'password validation' do
    context 'with a valid password' do
      it 'passes validation' do
        validation = AccountBlock::PasswordValidation.new(valid_password)
        expect(validation).to be_valid
      end
    end
    context 'with an invalid password' do
      it 'fails validation for missing uppercase letter' do
        validation = AccountBlock::PasswordValidation.new(invalid_password_no_uppercase)
        expect(validation).not_to be_valid
        expect(validation.errors[:password]).to include("is invalid")
      end

      it 'fails validation for missing special character' do
        validation = AccountBlock::PasswordValidation.new(invalid_password_no_special_char)
        expect(validation).not_to be_valid
        expect(validation.errors[:password]).to include("is invalid")
      end

      it 'fails validation for missing digit' do
        validation = AccountBlock::PasswordValidation.new(invalid_password_no_digit)
        expect(validation).not_to be_valid
      end

      it 'fails validation for missing lowercase letter' do
        validation = AccountBlock::PasswordValidation.new(invalid_password_no_lowercase)
        expect(validation).not_to be_valid
      end

      it 'fails validation for password too short' do
        validation = AccountBlock::PasswordValidation.new(invalid_password_too_short)
        expect(validation).not_to be_valid
      end
    end
  end

  describe '.rules' do
    it 'returns the correct password rules' do
      expected_rules = "Password should be a minimum of 8 characters long," \
                       " contain both uppercase and lowercase characters, at" \
                       " least one digit, and one special character " \
                       '(!@#$&*?<>\',[]}{=-)(^%`~+.:;_).'
      expect(AccountBlock::PasswordValidation.rules).to eq(expected_rules)
    end
  end

  describe '.regex_string' do
    it 'returns the regex as a string' do
      expect(AccountBlock::PasswordValidation.regex_string).to eq("^(?=.*[A-Z])(?=.*[#!@$&*?<>',\\[\\]}{=\\-)(^%`~+.:;_])(?=.*[0-9])(?=.*[a-z]).{8,}$")
    end
  end
end