require 'rails_helper'

RSpec.describe BxBlockDashboard::CandidatesController, type: :controller do
	before(:each) do
		@role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    	@account = FactoryBot.create(:account, role_id: @role.id, full_phone_number: "8777654323", student_unique_id: "SA345", activated: true)
    	@token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
	end
	let!(:candidate) { create(:candidate) }

	before do
    	allow(controller).to receive(:current_user).and_return(@account)
    	allow(controller).to receive(:validate_json_web_token).and_return(true)
  	end

	describe 'GET #index' do
		it 'returns the last candidate and total count' do
			get :index
			expect(response).to have_http_status(:ok)
			json_response = JSON.parse(response.body)
			expect(json_response['data']['attributes']['total_candidates']).not_to be_nil
		end
	end

	describe 'POST #create' do
	  context 'when valid attributes' do	
		let(:valid_attributes) do
			{
				candidate: {
					name: 'Jhon',
					email: 'jhon@gmail.com',
					address: '123 Test Street'
				}
			}
		end
		it 'creates a new record' do
			post :create, params: valid_attributes
			expect {
				post :create, params: valid_attributes
			}.to change(BxBlockDashboard::Candidate, :count).by(1)
			expect(response).to have_http_status(:created)
			json_response = JSON.parse(response.body)
			expect(json_response['data']['attributes']).not_to be_nil
		end
	  end

	  context 'when invalid attributes' do
	  	let(:invalid_attributes) do
			{
				candidate: {
					name: '',
					email: 'jhon@gmail.com',
					address: '123 Test Street',
				}
			}
		end
		it 'does not create new candidate and returns error' do
			candidate = instance_double(BxBlockDashboard::Candidate, save: false, errors: { name: ["can't be blank"]})
			allow(BxBlockDashboard::Candidate).to receive(:new).and_return(candidate)
			post :create, params: invalid_attributes
			expect(response).to have_http_status(:unprocessable_entity)
			json_response = JSON.parse(response.body)
			expect(json_response['errors']['name']).to include("can't be blank")
		end
	  end
	end
end