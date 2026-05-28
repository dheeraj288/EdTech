require 'rails_helper'

RSpec.describe BxBlockDashboardguests::DashboardGuestsController, type: :controller do
	before(:each) do
		@role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    	@account = FactoryBot.create(:account, role_id: @role.id, full_phone_number: "8777654323", student_unique_id: "SA345", activated: true)
    	@token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
	end
    let!(:company) { create(:company) }
	let!(:dashboard_guest) { create(:dashboard_guest, account_id: @account.id, company: create(:company)) }
	let(:valid_attributes) { { data: { company: create(:company), invest_amount: 5000, data_of_invest: '2023-01-01' } } }
	let(:invalid_attributes) { { data: { company_id: nil, data_of_invest: '2023-01-01' } } }

	before do
    	allow(controller).to receive(:validate_json_web_token).and_return(true)
    	allow(BuilderJsonWebToken::JsonWebToken).to receive(:decode).and_return({"id" => @account.id})
    	allow(AccountBlock::Account).to receive(:find).with(@account.id).and_return(@account)
        allow(controller).to receive(:instance_variable_get).with(:@token).and_return(OpenStruct.new(id: @account.id))
  	end

  	describe 'GET #index' do
  		it 'returns a success response with all guests' do
  			get :index
  			expect(response).to have_http_status(:ok)
  			expect(JSON.parse(response.body)['data']).to be_present
  		end
  	end

  	# describe 'GET portfolio' do
  	# 	it 'returns a success response with portfolio guests for that account' do
  	# 		get :portfolio, params: { student_unique_id: @account.student_unique_id }
  	# 		expect(response).to have_http_status(:ok)
  	# 		expect(JSON.parse(response.body)['data']).to be_present
  	# 	end
  	# end

  	# describe 'POST #create' do
  	# 	context 'with valid params' do
  	# 		it 'creates dashboard guests and returns success' do
  	# 			post :create, params: valid_attributes
  	# 			expect(response).to have_http_status(:created)
  	# 			expect(JSON.parse(response.body)['data']).to be_present
  	# 		end
  	# 	end
  	# 	context 'with invalid params' do
  	# 		it 'does not create dashboard and returns error' do
  	# 			post :create, params: invalid_attributes
  	# 			expect(response).to have_http_status(:unprocessable_entity)
  	# 			expect(JSON.parse(response.body)['errors']).to be_present
  	# 		end
  	# 	end
  	# end

  	describe 'GET #show' do
  	  context 'when guest exists' do
  		it 'returns success response with guests details' do
  			get :show, params: { id: dashboard_guest.id }
  			expect(response).to have_http_status(:ok)
  			expect(JSON.parse(response.body)['data']).to be_present
  		end
  	  end
  	  context 'when guest does not exists' do
  		it 'returns a 404 not found response' do
  			get :show, params: { id: -1 }
  			expect(response).to have_http_status(:not_found)
  			expect(JSON.parse(response.body)['message']).to eq("Guest with id -1 doesn't exists")
  		end
  	  end	
  	end

  	describe 'PUT #update' do
  		context 'with correct params' do
  			it 'update the requested guests and returns success' do
  				new_attributes = { data: { company: company, invest_amount: 7000, data_of_invest: '2023-02-01' } }
  				put :update, params: { id: dashboard_guest.id }.merge(new_attributes)
  				dashboard_guest.reload
  				expect(response).to have_http_status(:ok)
  			    expect(dashboard_guest.invest_amount).to eq(7000)
  			end
  		end

  		context 'with incorrect params' do
  			it 'does not update the requested guests and returns errors' do
  				put :update, params: invalid_attributes.merge(id: dashboard_guest.id)
  				expect(response).to have_http_status(:unprocessable_entity)
  			    expect(JSON.parse(response.body)['errors']).to be_present
  			end
  		end
  	end

  	describe 'DELETE #destroy' do
  		it 'destroy the requested guest and returns success' do
  			delete :destroy, params: { id: dashboard_guest.id }
  			expect(response).to have_http_status(:ok)
  			expect(JSON.parse(response.body)['success']).to eq(true)
  		end
  	end

end