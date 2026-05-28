
require 'rails_helper'

RSpec.describe BxBlockAddress::AddressesController, type: :controller do
  before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
     @address = BxBlockAddress::Address.find_or_create_by(country: "India", address: "NEW york", addressble_id: @teacher.id, addressble_type: @teacher, address_type: 0)
  end

  describe "GET #index" do
      it "returns a list of all addresses" do
        get :index, params: {token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("data")
      end
  end

  describe "PATCH #update" do

    let(:update_params) { { id: @address.id, token: @teacher_token, address: { latitude: '13.0827', longitude: '80.2707' } } }

    context "with valid params" do
      it "updates the address and returns a success message" do
        patch :update, params: update_params
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("data")
      end
    end
  end

  describe "DELETE #destroy" do
    context "when the address exists" do
      it "deletes the address and returns a success message" do
          delete :destroy, params: { id: @address.id, token: @teacher_token }
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("message")
      end
    end
  end

end
