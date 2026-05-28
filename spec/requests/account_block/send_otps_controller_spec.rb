require 'rails_helper'

RSpec.describe AccountBlock::Accounts::SendOtpsController, type: :controller do
  describe 'POST #create' do
    let(:valid_params) do
      {
        data: {
          type: 'sms_otps',
          attributes: {
            full_phone_number: '1234567890'
          }
        }
      }
    end

    let(:invalid_params) do
      {
        data: {
          type: 'sms_otps',
          attributes: {
            full_phone_number: '1234567890',
            activated: true
          }
        }
      }
    end

    context 'when the account is not activated' do
      it 'creates a new OTP' do
        post :create, params: valid_params
        expect(response.status).to eq(422)
        expect(JSON.parse(response.body)["errors"][0]["full_phone_number"]).to eq("Invalid or Unrecognized Phone Number")
      end
    end

    context 'when the account is already activated' do
      before do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
        @school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School1234", phone_number: "8785550965")
        create(:account, full_phone_number: '1234567890', activated: true, role_id:@role.id, school_id: @school.id)
      end

      it 'returns an error' do
        post :create, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['errors']).to include({"full_phone_number"=>"Invalid or Unrecognized Phone Number"})
      end
    end
  end
end
