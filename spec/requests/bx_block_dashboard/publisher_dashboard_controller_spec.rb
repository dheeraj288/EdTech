require 'rails_helper'

RSpec.describe BxBlockDashboard::PublisherDashboardController, type: :controller do
  before(:each) do
    
    @publisher_role =FactoryBot.create(:role, name: "Publisher")
    @publisher_account = FactoryBot.create(:account, role_id: @publisher_role.id, bank_account_number: 2374289846503)    
    @publisher_token = BuilderJsonWebToken.encode(@publisher_account.id)

    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @account = FactoryBot.create(:account, role_id: @role.id, full_phone_number: "8777654323", student_unique_id: "SA345", activated: true)
    @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
  end

  describe 'GET #index' do

    it 'returns success data without applying filters to it' do
      params = { token: @publisher_token}
      get :index, params: params
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("top_selling_books")
      expect(response.body).to include("top_buyers")
    end

    it 'returns success with weekly filtered data' do
      params = { token: @publisher_token, filter_type: "weekly"}
      get :index, params: params
      expect(response).to have_http_status(:ok)
    end

    it 'returns success with monthly filtered data' do
      params = { token: @publisher_token, filter_type: "monthly"}
      get :index, params: params
      expect(response).to have_http_status(:ok)
    end

    it 'returns 400(unauthorised) with error message' do
      params = { token: @token, filter_type:"yearly"}
      get :index, params: params
      expect(response).to have_http_status(400)
    end
  end

  describe 'POST #school_details' do

    it 'returns success with monthly filtered data' do
      params = { token: @publisher_token, search_term: "test2", filter_type: "monthly"}
      post :school_details, params: params
      expect(response).to have_http_status(:ok)
    end

    it 'returns success with yearly filtered data' do
      params = { token: @publisher_token, search_term: "test1", filter_type: "yearly"}
      post :school_details, params: params
      expect(response).to have_http_status(:ok)
    end

    it 'returns success with weekly filtered data' do
      params = { token: @publisher_token, filter_type: "weekly"}
      post :school_details, params: params
      expect(response).to have_http_status(:ok)
    end

    it 'returns 400(unauthorised) with error message' do
      params = { token: @token}
      get :school_details, params: params
      expect(response).to have_http_status(400)
    end
  end

  describe "#overview" do 
    it 'gives the details for the overview section' do
      params = { token: @publisher_token}
      get :overview, params: params
      expect(response).to have_http_status(:ok)
    end

    it 'gives 400 error when user is not publisher' do
      params = { token: @token}
      get :overview, params: params
      expect(response).to have_http_status(400)
    end
  end

end
