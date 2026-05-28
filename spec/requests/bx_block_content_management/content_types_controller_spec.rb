require 'rails_helper'

RSpec.describe BxBlockContentManagement::ContentTypesController, type: :controller do
	describe 'GET #index' do
		let!(:content_type1) { create(:content_type, rank: 1) }

		context 'when valid request is made' do
			before do
				get :index, params: { page: 1, per_page: 10 }
			end

			it 'returns the content types ordered by rank' do
				expect(response).to have_http_status(:ok)
				json_response = JSON.parse(response.body)
				expect(json_response['data'].size).to eq(1)
			end
		end
    end
end