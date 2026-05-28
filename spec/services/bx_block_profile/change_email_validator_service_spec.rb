require 'rails_helper'

RSpec.describe BxBlockProfile::ChangeEmailValidator do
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

  let(:valid_email) { 'newemail@example.com' }
  let(:invalid_email) { 'invalid_email' }
  let(:validator) { described_class.new(@account.id, email) }

  describe 'validations' do
    context 'when account is present' do
      let(:email) { valid_email }
  context 'with a valid account type' do
    let(:account_type) { 'SomeOtherAccountType' }

    it 'is valid' do
      expect(validator).to be_valid
    end
  end

  context 'with an invalid account type' do
    let(:email) { valid_email }
    # let(:account_type) { 'AccountBlock::EmailAccount' }

    it 'adds an error for invalid account type' do
      allow(validator.account).to receive(:type).and_return("AccountBlock::EmailAccount")
      validator.valid?
      expect(validator.errors[:authentication]).to include('field cannot be edited')
    end
  end
end

context 'when account is not found' do
  let(:email) { valid_email }
  let(:validator) { described_class.new(nil, email) }

  it 'adds an error for account not found' do
    validator.valid?
    expect(validator.errors[:account]).to include('not found')
  end
end

context 'when email is invalid' do
  let(:email) { invalid_email }

  it 'adds an error for invalid email' do
    validator.valid?
    expect(validator.errors[:new_email]).to include('is not valid')
  end
end

  end
end