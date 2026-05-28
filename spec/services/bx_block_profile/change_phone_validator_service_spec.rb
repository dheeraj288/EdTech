require 'rails_helper'

RSpec.describe BxBlockProfile::ChangePhoneValidator do
  before(:each) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @school = BxBlockCategories::School.create(
      email: "support1@test.com",
      board: "UP Board",
      principal_name: "PP Singh",
      name: "AN International School123",
      phone_number: "8785556565"
    )
    @account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
    @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
  end

  describe 'validations' do
    context 'when account is not found' do
      let(:account_id) { nil }
      let(:new_phone) { '1234567890' }
      let(:validator) { described_class.new(account_id, new_phone) }
      it 'is invalid without an account' do
        expect(validator.valid?).to be false
        expect(validator.errors[:account]).to include('not found')
      end
    end

    context 'when account is found' do
      let(:account_id) { @account.id }
      let(:new_phone) { '1234567890' }
      let(:validator) { described_class.new(account_id, new_phone) }

      before do
        allow(AccountBlock::PhoneValidation).to receive(:new).and_return(double(valid?: true))
      end

      context 'when account type is valid' do
        it 'is valid with a valid account type' do
          expect(validator.valid?).to be true
        end
      end

      context 'when account type is invalid' do
        before do
          @invalid_account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true, type: 'AccountBlock::SmsAccount')
        end

        let(:account_id) { @invalid_account.id }

        it 'is invalid with an invalid account type' do
          expect(validator.valid?).to be false
          expect(validator.errors[:authentication]).to include('field cannot be edited')
        end
      end

      context 'when phone number is invalid' do
        before do
          allow(AccountBlock::PhoneValidation).to receive(:new).and_return(double(valid?: false))
        end

        it 'is invalid with an invalid phone number' do
          expect(validator.valid?).to be false
          expect(validator.errors[:new_phone_number]).to include('is not valid')
        end
      end
    end
  end
end