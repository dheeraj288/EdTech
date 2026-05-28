# spec/controllers/bx_block_profile/awards_controller_spec.rb

require 'rails_helper'

RSpec.describe BxBlockProfile::LanguagesController, type: :controller do
  before do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
    @teacher_profile = FactoryBot.create(:profile, account_id: @teacher.id)
  end

  describe "POST #create" do
    context "when jobseeker profile exists" do
      it "creates an award and returns status 201" do
        post :create, params: {token: @teacher_token, language: {
                        language: "french",
                        proficiency: "Advanced"
                          }
                    }
        expect(response).to have_http_status(:created)
        expect(response.body).to include("data")
        expect(response.body).to include("id")
        expect(response.body).to include("type")
      end
    end    
  end

  describe "GET #index" do
    context "when lang exist" do
      it "returns the list of hobbies with status 200" do
        get :index, params: {token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("languages")
      end
    end

  end

  describe "GET #show" do
    context "when hobbies exists" do
      it "returns the lang with status 200" do
        lang = BxBlockProfile::Language.create({language: "Hindi",
                        proficiency: "Advanced", profile_id: @teacher_profile.id})
        get :update, params: { id: lang.id, token: @teacher_token , language: {
                        language: "English",
                        proficiency: "Advanced"
                          }}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("meta")
      end
    end
  end

  describe "DELETE #destroy" do
    context "when lang does not exist" do
      it "returns an error message with status 200" do
        delete :destroy, params: { id: 99, token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("meta")
      end
    end
  end

  def json_response
    JSON.parse(response.body)
  end
end
