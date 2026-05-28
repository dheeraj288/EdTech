require 'rails_helper'

RSpec.describe BxBlockComments::CommentsController, type: :controller do
before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
    @comment = BxBlockComments::Comment.create(account_id: @teacher.id, commentable_id: @teacher.id, commentable_type: AccountBlock::Account, comment: "TEsT comment")
  end
  describe 'GET #index' do
    it 'returns a list of comments' do
      get :index, params: {token: @teacher_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
    end
  end

  describe 'GET #create' do
    it 'creates a comments with give params' do
      get :create, params: {token: @teacher_token, comment: {commentable_type: AccountBlock::Account, commentable_id: @teacher.id, comment: "jajaa"}}
      expect(response).to have_http_status(201)
       expect(response.body).to include("data")
    end

    it 'when invalid token is given' do
      get :create, params: {token: "1234"}
      expect(response).to have_http_status(400)
      expect(response.body).to include("errors")
    end
  end

  describe "GET #show" do
    it "returns the requested comment" do
      get :show, params: { id: @comment.id, token: @teacher_token}
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("data")
    end
  end

  describe "PATCH #update" do

    it "updates the comment and returns it" do
      patch :update, params: { id: @comment.id, comment: {comment: "test"}, token: @teacher_token }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("data")     
    end
  end

  describe "DELETE #destroy" do
    it "deletes the comment and returns a success message" do
        delete :destroy, params: { id: @comment.id,token: @teacher_token }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("message")
    end
  end 
end
