require 'rails_helper'

RSpec.describe BxBlockContentManagement::TagsController, type: :controller do
	before do
		ActsAsTaggableOn::Tag.create!(name: 'tag1')
		ActsAsTaggableOn::Tag.create!(name: 'tag2')
		ActsAsTaggableOn::Tag.create!(name: 'tag3')
	end

	describe 'GET #index' do
		before do
			get :index, params: { page: 1, per_page: 2 }
		end

		it 'returns correct number of tags per page' do
			expect(response).to have_http_status(:ok)
			expect(JSON.parse(response.body)['data'].size).to eq(2)
		end
	end
end