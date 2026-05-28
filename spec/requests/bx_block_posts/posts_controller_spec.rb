require 'rails_helper'
require 'spec_helper'

RSpec.describe BxBlockPosts::PostsController, type: :controller do
  before(:each) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    @account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
    @category = BxBlockCategories::Category.create(name: 'Test Category')
    @sub_category = BxBlockCategories::SubCategory.create(name: 'Test Subcategory')
    @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
  end

  let!(:post) { create(:post, account: @account, category: @category, sub_category: @sub_category) }
  
  let(:valid_post_params) do
    {
      name: 'Test post',
      description: 'Test description',
      category_id: @category.id,
      sub_category_id: @sub_category.id,
      account_id: @account.id,
      token: @token
    }
  end

  let(:invalid_post_params) do
    {
      name: '',
      description: 'Test description',
      category_id: nil,
      sub_category_id: 1,
      account_id: @account.id
    }
  end

  before do
    allow(controller).to receive(:current_user).and_return(@account)
    allow(controller).to receive(:validate_json_web_token).and_return(true)
  end

  describe 'GET #index' do
   context 'when posts are present' do 
    it 'returns a list of posts' do
      get :index

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['data']).not_to be_empty
    end
   end

   context 'when no posts are present' do
    before { BxBlockPosts::Post.delete_all }
    it 'returns an empty list' do
      get :index
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['data']).to be_empty
    end
   end
  end

  

  describe 'Get #show' do
    context 'when post exists' do
      it 'returns the post' do
        get :show, params: { id: post.id }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data']).not_to be_empty
      end
    end
  end

  describe 'PUT #update' do
    context 'with valid parameters' do
      it 'updates the post' do
        put :update, params: { id: post.id }.merge(valid_post_params)
        expect(response).to have_http_status(:ok)
        post.reload
        expect(post.name).to eq('Test post')
      end
    end

    context 'when the post is not found' do
      it 'returns a not found errors' do
        put :update, params: { id: -1 }.merge(valid_post_params)
        expect(response).to have_http_status(:not_found)
        expect(response.body).to include("errors")
      end
    end

    # context 'with invalid parameters' do
    #   it 'does not update and returns error' do
    #     put :update, params: { id: post.id }.merge(invalid_post_params)
    #     byebug
    #     expect(response).to have_http_status(:unprocessable_entity)

    #   end
    # end
  end

  describe 'DELETE #destroy' do
    context 'when the post exists' do
      it 'delete the post' do
        expect {
          delete :destroy, params: { id: post.id }
        }.to change(BxBlockPosts::Post, :count).by(-1)
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['message']).to eq('Post deleted succesfully!')
      end
    end

    context 'when the post does not exists' do
      it 'returns an not found error' do
        delete :destroy, params: { id: -1 }
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['errors']).not_to be_empty
      end
    end
  end

  describe 'GET #search' do
    context 'when query matches posts' do
      it 'returns matching posts' do
        get :search, params: { query: post.description }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data']).not_to be_nil
      end
    end
  end

end