require 'rails_helper'

RSpec.describe BxBlockLike::LikesController, type: :controller do
 before(:each) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    @account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
    @category = BxBlockCategories::Category.create(name: 'Test Category')
    @sub_category = BxBlockCategories::SubCategory.create(name: 'Test Subcategory')
    @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
  end

    let!(:likeable) { create(:post, account: @account, category: @category, sub_category: @sub_category) }
	let(:like) { BxBlockLike::Like.create(like_by_id: @account.id, likeable: likeable) }

	before do
      allow(controller).to receive(:current_user).and_return(@account)
      allow(controller).to receive(:validate_json_web_token).and_return(true)
    end

	describe 'GET #index' do
		context 'when likes exists' do
			before { like }

			it 'successfull response with likes' do
				get :index, params: { like_type: 'post' }
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['data'].size).to eq(1)
			end
		end

		context 'when no likes exists' do
			it 'returns an empty array' do
				get :index, params: { like_type: 'post' }
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['data']).to eq([])
			end
		end
	end

	describe 'POST #create' do
		context 'when valid parameters are provided' do
			let(:valid_params) do
				{
					data: {
						attributes: {
							likeable_id: likeable.id,
							likeable_type: 'BxBlockPosts::Post'
						}
					}
				}
			end

			it 'creates a new like and returns success' do
				expect {
					post :create, params: valid_params
				}.to change(BxBlockLike::Like, :count).by(1)
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['data']).to include('id')
			end
		end

		context 'when invalid parameters are provided' do
			let(:invalid_params) do
				{
					data: {
						attributes: {
							likeable_id: nil,
							likeable_type: 'BxBlockPosts::Post'
						}
					}
				}
			end

			it 'returns an error message' do
				post :create, params: invalid_params
				expect(response).to have_http_status(:unprocessable_entity)
				expect(JSON.parse(response.body)['errors']).to be_present
			end
		end
	end

	describe 'DELETE #destroy' do
		context 'when the like exists' do
			before { like }

			it 'destroy the like and returns success' do
				expect {
					delete :destroy, params: { id: like.id }
				}.to change(BxBlockLike::Like, :count).by(-1)
				expect(response).to have_http_status(:ok)
				expect(JSON.parse(response.body)['message']).to eq('Successfully destroy')
			end
		end

		context 'when the like does not exists' do
			it 'returns a not found message' do
				delete :destroy, params: { id: -1 }
				expect(response).to have_http_status(:not_found)
				expect(JSON.parse(response.body)['message']).to eq('Not found')
			end
		end
	end
end