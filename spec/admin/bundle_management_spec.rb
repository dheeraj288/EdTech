require 'rails_helper'
require 'spec_helper'

include Warden::Test::Helpers
RSpec.describe Admin::BundleManagementsController, type: :controller do
  include Devise::Test::ControllerHelpers
  render_views

  # let!(:ebook1) { create(:ebook, id: 1) }
  # let!(:ebook2) { create(:ebook, id: 2) }

  before(:each) do
    @school = FactoryBot.create(:school, name: "BSPPS", phone_number: 7896543216)
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Teacher")
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id,)
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
    @bundle = FactoryBot.create(:bundle_management, class_division: @class_division)
    @admin = AdminUser.find_or_create_by(email: "superadmin@example.com")
    @admin.role = "super_admin"
    @admin.password = "password"
    @admin.save
    sign_in @admin
  end

  describe "get#create" do
    it "create new bundle" do
      post :create, params: {title: "TEST BUNDLE1", description: "qqqq", revised_total_pricing: 1090, board: "CBSE", class_division_id: @class_division.id, tag: "test tag"}
      expect(response).to have_http_status(200)
    end
  end

  describe "get#new" do
    it "create new bundle" do
      post :new, params: {title: "TEST BUNDLE2", description: "abq", revised_total_pricing: 1000, board: "HSBC", class_division_id: @class_division.id, tag: "test"}
      expect(response).to have_http_status(200)
    end
  end

  describe "destroy action" do
    it "destroys the bundle and redirects to the class_division path" do
  
        delete :destroy, params: { id: @bundle.id }
      end
  end

  describe "GET #edit" do
      it "renders the edit template" do
        get :edit, params: { id: @bundle.id }
      end
  end

  describe 'PATCH #update' do
    it 'updates the undle with given params' do
      patch :update, params: { id: @bundle.id, bundle_management: { title: "test bundle 33333"} }
         @bundle.reload
      expect(response).to have_http_status(302)
    end
  end

end