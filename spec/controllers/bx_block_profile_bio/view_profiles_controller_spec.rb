# spec/controllers/bx_block_profile_bio/view_profiles_controller_spec.rb
require 'rails_helper'

RSpec.describe BxBlockProfileBio::ViewProfilesController, type: :controller do
  
  before(:each) do
      @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
      @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
      @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id, activated: true)
      @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
  end
  describe 'GET #index' do
    
    it 'returns a list of profiles' do
      pview = BxBlockProfileBio::ViewProfile.create(account_id: @teacher.id, view_by_id: @teacher.id)
      get :index, params: {token: @teacher_token, filter_by: "oldest_first"}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
      # expect(response.body).to include("id")
    end
    it 'returns a list of profiles without filters' do
      pview = BxBlockProfileBio::ViewProfile.create(account_id: @teacher.id, view_by_id: @teacher.id)
      get :index, params: {token: @teacher_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
      # expect(response.body).to include("id")
    end
  end

  describe 'POST #create' do
    let(:valid_params) do
      { 
        token: @teacher_token,
        data: {
          attributes: {
            account_id: @teacher.id
          }
        }
      }
    end

    context 'when the view profile is successfully created' do
      it 'creates a new view profile and returns status ok' do
        post :create, params: valid_params
        expect(response).to have_http_status(:ok)
      end
    end

    
  end
end
