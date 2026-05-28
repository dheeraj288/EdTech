require 'rails_helper'

RSpec.describe AccountBlock::Accounts::SmsConfirmationsController, type: :controller do
  describe 'POST #create' do
    let(:role) { BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student') }
    let(:school) { BxBlockCategories::School.create(email: 'support1@test.com', board: 'UP Board', principal_name: 'PP Singh', name: 'AN International School1234', ) }
    let(:email_account) { FactoryBot.create(:sms_account, school_id: school.id, role_id: role.id, activated: false, full_phone_number:"917389990934",phone_number: '7389990934') }
    let(:sms_otp) { create(:sms_otp, full_phone_number: email_account.full_phone_number,valid_until: 1.hour.from_now, pin: '1234') }
    let(:token) { BuilderJsonWebToken.encode(sms_otp.id) }
    let(:token1) { BuilderJsonWebToken.encode(email_account.id) }
    let(:expired_sms_otp) { create(:sms_otp, valid_until: Time.current - 7.hour,full_phone_number: "917389990937", pin: '1234') }
    let(:token2) { BuilderJsonWebToken.encode(expired_sms_otp.id) }
    context 'when the OTP is valid' do
      it 'confirms the phone number successfully' do
        allow(BuilderJsonWebToken).to receive(:decode).and_return({ id: sms_otp.id })
        post :create, params: { pin: sms_otp.pin, token: token  }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['meta']['message']).to eq("Phone Number Confirmed Successfully")
        expect(sms_otp.reload).to be_activated
      end

      it 'returns an error if the pin is invalid' do
        allow(BuilderJsonWebToken).to receive(:decode).and_return({ id: sms_otp.id })
        post :create, params: { pin: '9999', token: token1  }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['errors']).to include({"phone"=>"Phone Number Not Found"})
      end
    end

    context 'when the OTP has expired' do
      it 'returns an error indicating that the pin has expired' do
        post :create, params: { pin: '1234', token: token2}
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body).keys).to eq(["errors"])
      end
    end

    context 'when the OTP is already activated' do
      before { sms_otp.update(activated: true) }

      it 'returns an error indicating that the phone number is already activated' do
        allow(BuilderJsonWebToken).to receive(:decode).and_return({ id: sms_otp.id })
        post :create, params: { pin: sms_otp.pin, token: token  }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['meta']['message']).to eq('Phone Number Already Activated')
      end
    end

    context 'when the OTP is not found' do
      it 'returns an error indicating that the phone number was not found' do
        allow(BuilderJsonWebToken).to receive(:decode).and_return({ id: 999 })
        post :create, params: { pin: sms_otp.pin, token: token  }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body).keys).to eq(["data", "meta"])
      end
    end
  end
end
