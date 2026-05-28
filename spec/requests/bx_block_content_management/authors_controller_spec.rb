require 'rails_helper'

RSpec.describe BxBlockContentManagement::AuthorsController, type: :controller do
	let!(:author) { BxBlockContentManagement::Author.create!(name: "Sample Author", bio: "Sample Bio") }

	describe 'Get #show' do
		before { get :show, params: { id: author.id } }

		it 'returns the requested author' do
			expect(response).to have_http_status(:ok)
			expect(JSON.parse(response.body)['data']['id']).to eq(author.id.to_s)
		end
	end

	describe 'GET #index' do
		before { get :index, params: { page: 1, per_page: 10 } }

		it 'returns a list of authors' do
			expect(response).to have_http_status(:ok)
			expect(JSON.parse(response.body)['data']).to be_an(Array)
			expect(JSON.parse(response.body)['data'].first['id']).to eq(author.id.to_s)
		end
	end
end