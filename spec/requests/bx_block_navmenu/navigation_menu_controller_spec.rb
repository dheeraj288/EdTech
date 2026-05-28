require 'rails_helper'

RSpec.describe BxBlockNavmenu::NavigationMenuController, type: :controller do
  before do
  role = BxBlockRolesPermissions::Role.find_or_create_by(name: "group_admin")
  school = BxBlockCategories::School.create(email: FFaker::Internet.email, board: "UP Board", principal_name: "PP Singh", name: FFaker::Name.name, phone_number: "8785556565")
  @user = FactoryBot.create(:account, school_id: school.id, role_id: role.id, activated: true)
  @token = BuilderJsonWebToken.encode(@user.id)
    @valid_attributes = {
      position: 'Sample Menu',
      items: 'A sample navigation menu'
    }
    @invalid_attributes = {
      position: '',
      items: 'Invalid menu without name'
    }
    @navigation_menu = BxBlockNavmenu::NavigationMenu.create!(position: "test1", items:"test")
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      it 'creates a new NavigationMenu' do
        post :create, params: {token: @token, data: { attributes: @valid_attributes } }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)[0].keys).to eq(["id", "position", "items", "created_at", "updated_at"])
      end
    end
  end

  describe 'GET #index' do
    it 'returns a list of navigation menus' do
      get :index, params: {token: @token}
      expect(response).to have_http_status(:ok)
      
      result = JSON.parse(response.body)
      expect(result.size).to eq(1)
      expect(result[0].keys).to eq(["data"])
    end
  end
end
