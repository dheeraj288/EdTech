# spec/controllers/catalogues_controller_spec.rb
require 'rails_helper'

RSpec.describe BxBlockRolesPermissions::AccountDetailsController, type: :controller do

	before(:each) do
	    @admin_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'admin')
	    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
	    @admin = FactoryBot.create(:account, role_id: @admin_role.id, school_id: @school.id)
	    @admin_token = BuilderJsonWebToken::JsonWebToken.encode(@admin.id)
	end
  describe 'GET #index' do
    it 'returns a list of users' do
      get :list_users, params: {token: @admin_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
    end
  end
end