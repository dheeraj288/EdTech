# spec/controllers/bx_block_profile/awards_controller_spec.rb

require 'rails_helper'

RSpec.describe BxBlockProfile::AwardsController, type: :controller do
  
  let(:award_params) do
    {
      award: {
        title: "Best Employee",
        associated_with: "Tech Company",
        issuer: "Tech Awards",
        issue_date: "2023-01-15",
        description: "Award for best",
        make_public: true
      }
    }
  end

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
        post :create, params: {token: @teacher_token, award: {
                      title: "Best emp",
                      associated_with: "Tech Com",
                      issuer: "Tech",
                      issue_date: "2023-01-14",
                      description: "Award best performance",
                      make_public: true
                    }}
        expect(response).to have_http_status(:created)
        expect(response.body).to include("data")
        expect(response.body).to include("id")
        expect(response.body).to include("type")
      end
    end    
  end

  describe "GET #index" do
    context "when awards exist" do
      it "returns the list of awards with status 200" do
        get :index, params: {token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("meta")
      end
    end

  end

  describe "GET #show" do
    context "when award exists" do
      it "returns the award with status 200" do
        award = BxBlockProfile::Award.create({title: "Best E",associated_with: "Tech Comp",
        issuer: "Tech A",
        issue_date: "2023-01-16",
        description: "best performance",
        make_public: true}.merge(profile_id: @teacher_profile.id))
        get :show, params: { id: award.id, token: @teacher_token }
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("meta")
      end
    end
  end

  describe "DELETE #destroy" do
    # context "when award exists" do
    #   it "deletes the award and returns status 200" do
    #     delete :destroy, params: { id: award.id }
    #     expect(response).to have_http_status(:ok)
    #     expect(json_response['meta']['message']).to eq("Award Removed")
    #     expect(BxBlockProfile::Award.exists?(award.id)).to be_falsey
    #   end
    # end

    context "when award does not exist" do
      it "returns an error message with status 200" do
        delete :destroy, params: { id: 99, token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(json_response['meta']['message']).to eq("Record not found.")
      end
    end
  end

  def json_response
    JSON.parse(response.body)
  end
end
