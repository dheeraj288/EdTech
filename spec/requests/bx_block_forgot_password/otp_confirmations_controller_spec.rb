require 'rails_helper'

RSpec.describe BxBlockForgotPassword::OtpConfirmationsController, type: :controller do
  describe 'POST #create' do
    let(:role) {BxBlockRolesPermissions::Role.find_or_create_by(name: "teacher")}
    let(:school) {BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")}
    let(:account) {FactoryBot.create(:account, school_id: school.id, role_id: role.id)}
    let(:invalid_token) { 'invalid.token.here' }
    let(:otp) { FactoryBot.create(:account, pin: 123456, activated: false, role_id: role.id) }
    let(:valid_token) { BuilderJsonWebToken.encode(otp.id, { type: otp.class, account_id: account.id }, 5.minutes.from_now) }
    let(:expired_token) { BuilderJsonWebToken.encode(otp.id, { type: otp.class, account_id: account.id }, 5.minutes.ago) }
context 'with valid token and OTP code' do
  let(:params) do
    {
      data: 
      {
        token: valid_token,
        otp_code: otp.pin
      }
    }
  end

  it 'validates the OTP and activates it' do
    post :create, params: params
    expect(response).to have_http_status(:created)
    expect(response.body).to include('OTP validation success')
  end
end

context 'with expired token' do
  let(:params) do
    {
      data: 
      {
        token: expired_token,
        otp_code: otp.pin
      }
    }
  end

  it 'returns an error for expired OTP' do
    post :create, params: params
    expect(response).to have_http_status(:unauthorized)
    expect(response.body).to include('OTP has expired, please request a new one.')
  end
end

context 'with invalid token' do
  let(:params) do
    {
      data: 
      {
        token: invalid_token,
        otp_code: otp.pin
      }
    }
  end

  it 'returns an error for invalid token' do
    post :create, params: params
    expect(response).to have_http_status(:bad_request)
    expect(response.body).to include('Invalid token')
  end
end

context 'with incorrect OTP code' do
  let(:params) do
    {
      data: 
      {
        token: valid_token,
        otp_code: 654321
      }
    }
  end

  it 'returns an error for invalid OTP code' do
    post :create, params: params
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include('Invalid OTP code')
  end
end

context 'with missing token or OTP code' do
  let(:params) do
    {
      data: 
      {
        otp_code: otp.pin
      }
    }
  end
  let(:error_response) { 'Token and OTP code are required' }

  it 'returns an error for missing token' do
    post :create, params: params
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include(error_response)
  end

  it 'returns an error for missing OTP code' do
    params[:data][:token] = valid_token
    params[:data].delete(:otp_code)
    post :create, params: params
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include(error_response)
  end
end

context 'with non-existent OTP record' do
  let(:non_existent_otp_id) { otp.id + 100 } # Assuming this ID does not exist
  let(:valid_token_for_non_existent_otp) { BuilderJsonWebToken.encode(non_existent_otp_id, { type: otp.class, account_id: account.id }, 5.minutes.from_now) }

  let(:params) do
    {
      data: 
      {
        token: valid_token_for_non_existent_otp,
        otp_code: otp.pin
      }
    }
  end

  it 'returns an error for invalid token' do
    post :create, params: params
    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include('Token invalid')
  end
end
  end
end