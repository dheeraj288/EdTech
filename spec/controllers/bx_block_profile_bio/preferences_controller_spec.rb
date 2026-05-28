# spec/controllers/bx_block_profile_bio/view_profiles_controller_spec.rb
require 'rails_helper'

RSpec.describe BxBlockProfileBio::PreferencesController, type: :controller do
  
  before(:each) do
      @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
      @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
      @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id, activated: true)
      @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
      @teacher1 = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id, activated: true)
      @teacher_token1 = BuilderJsonWebToken::JsonWebToken.encode(@teacher1.id)
      @pview = BxBlockProfileBio::Preference.create(account_id: @teacher.id)
  end
  describe 'GET #index' do
    
    it 'returns a list of profiles' do
      get :index, params: {token: @teacher_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
      
    end
    it 'returns error if preferencesnot found' do
      get :index, params: {token: @teacher_token1}
      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("message")
      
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

    context 'when the Preference is successfully created' do
      it 'creates a new view profile and returns status ok' do
        BxBlockProfileBio::Preference.destroy_all
        post :create, params: valid_params
        expect(response).to have_http_status(:created)
         expect(response.body).to include("data")
      end
    end
  end

  describe 'PUT #update' do
    let(:valid_params) do
      { id: @pview.id,
        token: @teacher_token,
        data: {
          attributes: {
            account_id: @teacher.id
          }
        }
      }
    end
    let(:invalid_params) do
      { id: @pview.id,
        token: @teacher_token,
        data: {
          attributes: {
           
          }
        }
      }
    end
    
    it 'update preferences positive' do
      patch :update, params: valid_params
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
      
    end

    it 'update preferences negative' do
      patch :update, params: invalid_params
      expect(response).to have_http_status(422)
      expect(response.body).to include("data")
      
    end
  end

  describe 'reset_preferences #update' do
    
    
    it 'update preferences' do
      patch :reset_preference, params: {token: @teacher_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
      
    end
  end
end
