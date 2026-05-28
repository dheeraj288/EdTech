# spec/controllers/bx_block_annotations/annotations_controller_spec.rb

require 'rails_helper'

RSpec.describe BxBlockAnnotations::AnnotationsController, type: :controller do
  before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
    @annotation = BxBlockAnnotations::Annotation.find_or_create_by(
        title: 'Test Annotation',
        description: 'This is a test description',
        account_id: @teacher.id
      )
  end

  describe "GET #index" do
    it "returns a list of all annotations for the current account" do
      get :index, params: {token: @teacher_token}
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("data")
    end
  end

 


  describe "POST #create" do
    let(:valid_params) { { token: @teacher_token, title: 'New Annotation', description: 'This is a new annotation description' } }

    it "creates a new annotation and returns it" do
        post :create, params: {token: @teacher_token, title: 'New Annotation', description: 'This is a new annotation description'}

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("data")
    end
  end

  describe "GET #show" do
    it "returns the requested annotation" do
      get :show, params: { id: @annotation.id, token: @teacher_token}
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("data")
    end
  end

  describe "PATCH #update" do

    it "updates the annotation and returns it" do
      patch :update, params: { id: @annotation.id, title: 'Updated Title', description: 'Updated Description', token: @teacher_token }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("data")     
    end
  end

  describe "DELETE #destroy" do
    it "deletes the annotation and returns a success message" do
        delete :destroy, params: { id: @annotation.id,token: @teacher_token }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("message")
    end
  end  
end
