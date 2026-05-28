# spec/controllers/catalogues_controller_spec.rb
require 'rails_helper'

RSpec.describe BxBlockSettings::SettingsController, type: :controller do

	before(:each) do
	    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
	    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
	    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
	    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
	end
  describe 'GET #index' do
    it 'returns a list of settings' do
      get :index, params: {token: @teacher_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("settings")
      expect(response.body).to include("message")
    end
  end
end