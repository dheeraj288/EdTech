require 'rails_helper'

RSpec.describe BxBlockFedexIntegration::ShipmentsController, type: :controller do
 before do
  role = BxBlockRolesPermissions::Role.find_or_create_by(name: "group_admin")
  school = BxBlockCategories::School.create(email: FFaker::Internet.email, board: "UP Board", principal_name: "PP Singh", name: FFaker::Name.name, phone_number: "8785556565")
  @user = FactoryBot.create(:account, school_id: school.id, role_id: role.id, activated: true)
  @shipment  = BxBlockFedexIntegration::CreateShipment.create( auto_assign_drivers: false, requested_by: "Profile_67ff1b39-37f0-4f6c-aac7-71cf844b331a", shipper_id: "Profile_67ff1b39-37f0-4f6c-aac7-71cf844b331a")
  @token = BuilderJsonWebToken.encode(@user.id)
 end

  let(:valid_attributes) do
    { 
      shipment_id: '12345',
      carrier: 'FedEx',
      status: 'created',
      token: @token
    }
  end

  let(:invalid_attributes) do
    {
      shipment_id: nil,
      carrier: nil,
      status: nil,
      token: @token
    }
  end

  describe 'POST #create' do
    context 'with valid params' do
      it 'creates a new shipment' do
        post :create, params: valid_attributes
        expect(response).to have_http_status(:created)
        expect(JSON.parse(response.body)['shipment']).not_to be_nil
      end
    end
  end

  describe 'GET #show' do
    context 'when the shipment exists' do
      it 'returns the shipment' do
        get :show, params: { id: @shipment.id , token: @token}
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['shipment']).not_to be_nil
      end
    end

    context 'when the shipment does not exist' do
      it 'returns not found status' do
        get :show, params: { id: 'non-existent-id', token: @token }
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['errors']).to eq(["Record not found"])
      end
    end
  end
end
