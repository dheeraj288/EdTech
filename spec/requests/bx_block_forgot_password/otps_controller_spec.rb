require 'rails_helper'

RSpec.describe BxBlockForgotPassword::OtpsController, type: :controller do
  describe 'POST #create' do
    let(:valid_email) { 'test@example.com' }
    let(:invalid_email) { 'invalid@example.com' }
    let(:role) {BxBlockRolesPermissions::Role.find_or_create_by(name: "teacher")}
    let(:school) {BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")}
    let(:email_account) { FactoryBot.create(:account, email: valid_email, activated: true, school_id: school.id, role_id: role.id ) }
    let(:Sms_account) { FactoryBot.create(:sms_account, email: valid_email, activated: true, school_id: school.id, role_id: role.id ) }

    before do
      allow(AccountBlock::EmailAccount).to receive(:where).and_return([email_account])
      allow(AccountBlock::EmailAccount).to receive(:where).with("LOWER(email) = ? AND activated = ?", invalid_email.downcase, true).and_return([])
    end

   context 'when email is provided' do
    let(:params) do
      {
        data: {
          type: 'otps',
          attributes: {
            email: valid_email
          }
        }
      }
    end

  context 'with invalid email' do
    it 'returns an error when account not found' do
      params[:data][:attributes][:email] = invalid_email
      post :create, params: params
      expect(response).to have_http_status(:not_found)
      expect(response.body).to include('Account not found')
    end
  end

  context 'with valid email' do
    it 'send otp email' do
      params[:data][:attributes][:email] = valid_email
      post :create, params: params
      response_body = JSON.parse(response.body)
      account_otp = AccountBlock::EmailOtp.where(email: email_account.email)&.first&.pin
      expect(response_body['meta']['otp']).to eq(account_otp)
      expect(response).to have_http_status(:created)
    end
  end

  context 'when email is not provided' do
    it 'returns an error when email is not provided' do
      params = {
        data: {
          type: 'otps',
          attributes: {
            # No email provided here
          }
        }
      }
      post :create, params: params
      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['errors'][0]["otp"]).to include("Email required")
    end
  end

  context 'when OTP fails to save' do
    it 'returns an error when failed to generate otp' do
      allow_any_instance_of(AccountBlock::EmailOtp).to receive(:save).and_return(false)
      allow_any_instance_of(AccountBlock::EmailOtp).to receive_message_chain(:errors, :full_messages).and_return(["Failed to generate OTP"])

      params = {
        data: {
          type: 'otps',
          attributes: {
            email: valid_email
          }
        }
      }
      post :create, params: params
      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body).keys).to eq(["errors"])
    end
  end
end
  end
end

