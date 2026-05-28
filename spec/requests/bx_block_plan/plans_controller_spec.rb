require 'rails_helper'
require 'spec_helper'

RSpec.describe BxBlockPlan::PlansController, type: :controller do
	describe 'GET #index' do
		context 'when there are plans' do
			before do
				create_list(:plan, 3)
				get :index
			end

			it 'returns the list of plans' do
				expect(response).to have_http_status(:ok)
				json_response = JSON.parse(response.body)
				expect(json_response['plans'].size).to eq(3)
			end
		end

		context 'when there are no plans' do
			before do
				get :index
			end

			it 'returns an empty array' do
				expect(response).to have_http_status(:ok)
				json_response = JSON.parse(response.body)
				expect(json_response['data']).to eq([])
			end
		end
	end
end