require 'rails_helper'

RSpec.describe BxBlockDashboardguests::CompaniesController, type: :controller do
	before(:each) do
		@role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    	@account = FactoryBot.create(:account, role_id: @role.id, full_phone_number: "8777654323", student_unique_id: "SA345", activated: true)
    	@token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
	end

	let!(:company) { create(:company) }
	let(:valid_params) do
		{
			data: {
				company_name: 'Test Company',
				company_holder: 'Test Company Holder'
			}
		}
	end
	let(:invalid_params) { { data: { company_name: '', company_holder: '' } } }

	before do
		# allow(controller).to receive(:current_user).and_return(@account)
    	allow(controller).to receive(:validate_json_web_token).and_return(true)
    	allow(BuilderJsonWebToken::JsonWebToken).to receive(:decode).and_return({"id" => @account.id})
    	allow(AccountBlock::Account).to receive(:find).with(@account.id).and_return(@account)
  	end

  	describe 'GET #index' do
  		it 'returns a list of company' do
  			get :index
  			expect(response).to have_http_status(:ok)
  			expect(JSON.parse(response.body)).not_to be_empty
  		end
  	end

  	describe 'GET #show' do
  	  context 'when the company exists' do
  		it 'returns the company' do
  			get :show, params: { id: company.id }
  			expect(response).to have_http_status(:ok)
  			expect(JSON.parse(response.body)['data']['id']).to eq(company.id.to_s)
  		end
  	  end
  	  context 'when the company does not exists' do
  	  	it 'returns a not found error' do
  			get :show, params: { id: -1 }
  			expect(response).to have_http_status(:not_found)
  			expect(JSON.parse(response.body)['message']).to eq("Company with id -1 doesn't exists")
  	    end
  	  end
  	end

  	# describe 'POST #create' do
  	# 	context 'with valid params' do
  	# 		it 'creates a new company' do
  	# 			post :create, params: valid_params
  	# 			expect(response).to have_http_status(:created)
  	# 			expect(JSON.parse(response.body)['data']['attributes']['company_name']).to eq('Test Company')
  	# 		end
  	# 	end

  	# 	context 'with invalid params' do
  	# 		it 'does not create new company' do
  	# 			post :create, params: invalid_params
  	# 			expect(response).to have_http_status(:unprocessable_entity)
  	# 		end
  	# 	end
  	# end

  	describe 'PUT #update' do
  		context 'with valid params' do
  			it 'updates the company' do
  				put :update, params: { id: company.id, data: { company_name: 'Updated Name' }}
  				company.reload
  				expect(company.company_name).to eq('Updated Name')
  				expect(response).to have_http_status(:ok)
  			end
  		end

  		context 'with invalid params' do
  			it 'does not update the company' do
  				put :update, params: { id: company.id, data: { company_name: '' } }
  				expect(response).to have_http_status(:unprocessable_entity)
  				expect(JSON.parse(response.body)['errors']).to eq(["Company name can't be blank"])
  			end
  		end
  	end

  	describe 'DELETE #destroy' do
  		it 'deletes the company' do
  			delete :destroy, params: { id: company.id }
  			expect(response).to have_http_status(:ok)
  			expect(JSON.parse(response.body)['success']).to eq(true)
  		end
  	end
end