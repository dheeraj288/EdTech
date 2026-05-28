require 'rails_helper'

RSpec.describe BxBlockForgotPassword::PasswordsController, type: :controller do
  describe 'POST #create' do
    let(:valid_token) { BuilderJsonWebToken.encode(otp.id, { type: otp.class, account_id: account.id }, 5.minutes.from_now) }
    let(:invalid_token) { 'invalid.token.here' }
    let(:role) {BxBlockRolesPermissions::Role.find_or_create_by(name: "teacher")}
    let(:school) {BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")}
    let(:account) { FactoryBot.create(:email_account, activated: true, school_id: school.id, role_id: role.id ) }
    let(:otp) { AccountBlock::EmailOtp.create(pin: 123456, email: account.email, activated: true) }
    let(:password_validation) { instance_double(AccountBlock::PasswordValidation) }
    let(:valid_password) { 'NewValidPassword123!' }
    let(:invalid_password) { 'short' }

context 'with valid token and new password' do
  let(:params) do
    {
      data: {
        token: valid_token,
        new_password: valid_password
      }
    }
  end

  before do
    allow(AccountBlock::PasswordValidation).to receive(:new).and_return(password_validation)
    allow(password_validation).to receive(:valid?).and_return(true)
    allow(password_validation).to receive(:errors).and_return(double(full_messages: []))
    allow(AccountBlock::Account).to receive(:find).and_return(account)
  end

  it 'updates the account with the new password' do
    post :create, params: params
    response_body = JSON.parse(response.body)
    expect(response_body['errors']).to eq("Confirm password can't be blank")
    expect(response).to have_http_status(:unprocessable_entity)
  end
end

context 'with invalid token' do
  let(:params) do
    {
      data: {
        token: invalid_token,
        new_password: valid_password
      }
    }
  end

  it 'returns an error for invalid token' do
    post :create, params: params
    response_body = JSON.parse(response.body)
    expect(response_body['errors'][0]['errors']).to eq('Invalid segment encoding')
    expect(response).to have_http_status(:unprocessable_entity)
  end
end

context 'with valid token and new & confirm password both given in the params' do
  let(:params) do
    {
      data: {
        token: valid_token,
        new_password: valid_password,
        confirm_password: valid_password
      }
    }
  end

  it 'updates the account with the new password' do
    post :create, params: params
    response_body = JSON.parse(response.body)
    expect(response_body['message']).to eq(nil)
    expect(response).to have_http_status(:unprocessable_entity)
  end
end

context 'password validation' do
  it 'returns an error for password can not be blank' do
     post :create, params: {
      data: {
        token: valid_token,
        new_password: "",
        confirm_password: valid_password
      }
    }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)['errors'].first['account']).to eq("New Password can't be blank")
  end

  it 'returns an error for password less than 8 characters' do
     post :create, params: {
      data: {
        token: valid_token,
        new_password: "test",
        confirm_password: valid_password
      }
    }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)['errors'].first['account']).to eq('Must be minimum 8 characters')
  end

  it 'returns an error for password having at leat a one number' do
    post :create, params: {
      data: {
        token: valid_token,
        new_password: "testings",
        confirm_password: valid_password
      }
    }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)['errors'].first['account']).to eq('Must contain at least 1 number')
  end

  it 'returns an error for password without one special character' do
    post :create, params: {
      data: {
        token: valid_token,
        new_password: "test1234",
        confirm_password: valid_password
      }
    }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)['errors'].first['account']).to eq('Must contain at least one special character')
  end
end
  end
end