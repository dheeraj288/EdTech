require 'rails_helper'
require 'spec_helper'

include Warden::Test::Helpers
RSpec.describe Admin::AccountGroupsController, type: :controller do
  include Devise::Test::ControllerHelpers
  render_views

  before(:each) do
    
    @admin = AdminUser.create!(
      email: 'unique_admin@example.com', 
      password: 'password', 
      password_confirmation: 'password',
      role: "super_admin"
    )

    sign_in @admin

    # Creating a sample group for testing
    @group = BxBlockAccountGroups::Group.create!(
      name: 'Test Group', 
    )
    @account_group = BxBlockAccountGroups::AccountGroup.create!(account_id: 1, account_groups_group_id: @group.id)
  end

  describe "GET #index" do
    it "displays the index page successfully" do
      get :index
      expect(response).to have_http_status(200)
      expect(response.body).to include('Test Group')
      expect(response.body).to include(@group.settings.to_s)
      expect(response.body).to include(@group.account_ids.join(','))
    end
  end
end
