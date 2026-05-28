require 'rails_helper'

RSpec.describe 'BxBlockAccountGroups::Groups', type: :request do
  before do
    @group = BxBlockAccountGroups::Group.create!(name: "Test Group")
    role = BxBlockRolesPermissions::Role.find_or_create_by(name: "group_admin")
    school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    account = FactoryBot.create(:account, school_id: school.id, role_id: role.id, activated: true)
    @token = BuilderJsonWebToken.encode(account.id)
    @group_path = "/bx_block_account_groups/groups"
    @id_path = "/bx_block_account_groups/groups/#{@group.id}"
  end

  describe 'GET #index' do
    it 'returns a list of groups' do
      get @group_path, headers: { token: @token }
      data = JSON.parse(response.body)                                                                 
      expect(data).to have_key("data")
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'GET #show' do
    it 'returns the details of an existing group' do
      get @id_path, headers: { token: @token }
      data = JSON.parse(response.body)                                                                 
      expect(data).to have_key("data")
      expect(response).to have_http_status(:ok)
    end

    it 'returns a not found response for a non-existing group' do
      get "/bx_block_account_groups/groups/99999", headers: { token: @token }
      data = JSON.parse(response.body)
      expect(data["errors"][0]["message"]).to eq("Group not found")
      expect(response).to have_http_status(404)
    end
  end

  describe 'POST #create' do
    it 'creates a new group and returns the group details' do
      post @group_path, 
           params: { group: { name: "New Group" } }, 
           headers: { token: @token }
      data = JSON.parse(response.body)                                                                 
      expect(data).to have_key("data")
      expect(response).to have_http_status(:created)
    end

    it 'returns an error when creation fails' do
      post @group_path, 
           params: { group: { name: "" } }, 
           headers: { token: @token }
    
      data = JSON.parse(response.body)
      expect(data["errors"]["name"]).to eq(["can't be blank"])
      expect(response).to have_http_status(422)
    end
  end

  describe 'PUT #update' do
    it 'updates an existing group and returns the updated details' do
      put @id_path, 
          params: { group: { name: "Updated Group" } }, 
          headers: { token: @token }       
      data = JSON.parse(response.body)                                                                 
      expect(data).to have_key("data")
      expect(data["data"]["attributes"]["name"]).to eq("Updated Group")
      expect(response).to have_http_status(:ok)
    end

    it 'returns an error when update fails' do
      put @id_path, 
          params: { group: { name: "" } }, 
          headers: { token: @token }
      data = JSON.parse(response.body)
      expect(data["errors"]["name"]).to eq(["can't be blank"])
      expect(response).to have_http_status(422)
    end
  end

  describe 'DELETE #destroy' do
    it 'deletes the group and confirms deletion' do
      delete @id_path, headers: { token: @token }
      data = JSON.parse(response.body)
      expect(data["message"]).to eq("Group deleted successfully!")
      expect(response).to have_http_status(:ok)
    end
  end
end
