# spec/controllers/bx_block_profile/awards_controller_spec.rb

require 'rails_helper'

RSpec.describe BxBlockProfile::EmploymentTypesController, type: :controller do
  before do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
    @teacher_profile = FactoryBot.create(:profile, account_id: @teacher.id)
  end

  describe "POST #create" do
    context "when jobseeker profile exists" do
      it "creates an employment_type and returns status 201" do
        post :create, params: {token: @teacher_token, employment_type: {
                        employment_type_name: "Temp"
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
    context "when awards exist" do
      it "returns the list of emp types with status 200" do
        get :index, params: {token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("data")
      end
    end

  end

  describe "GET #show" do
    context "when award exists" do
      it "returns the award with status 200" do
        emp_type = BxBlockProfile::EmploymentType.create({employment_type_name: "temp"})
        get :show, params: { id: emp_type.id, token: @teacher_token }
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("data")
      end
    end
  end

end
