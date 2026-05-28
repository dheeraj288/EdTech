require 'rails_helper'
require 'spec_helper'

include Warden::Test::Helpers
RSpec.describe Admin::BundlesController, type: :controller do
  include Devise::Test::ControllerHelpers
  render_views

  before(:each) do
    @school = FactoryBot.create(:school, name: "BSPPS", phone_number: 7896543216)
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Teacher")
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
    @bundle = FactoryBot.create(:bundle_management, class_division: @class_division)
    @admin = AdminUser.find_or_create_by(email: "superadmin@example.com")
    @admin.role = "super_admin"
    @admin.password = "password"
    @admin.save
    sign_in @admin
  end

  describe "GET #edit" do
    it "renders the edit template" do
      get :edit, params: { id: @bundle.id }
      expect(response).to render_template(:edit)
    end
  end

  describe 'PATCH #update' do
    it 'updates the bundle with valid params' do
      patch :update, params: { id: @bundle.id, bundle_management: { title: "Updated Title" } }
      @bundle.reload
      expect(@bundle.title).to eq("Updated Title")
      expect(response).to redirect_to(admin_class_division_path(@bundle.class_division_id))
    end

    it 'fails to update with invalid params' do
      patch :update, params: { id: @bundle.id, bundle_management: { title: "" } }
      expect(response).to render_template(:edit)
    end
  end

  describe "DELETE #destroy" do
    it "destroys the bundle and redirects" do
      expect {
        delete :destroy, params: { id: @bundle.id }
      }.to change(BxBlockBulkUploading::BundleManagement, :count).by(-1)
      expect(response).to redirect_to(admin_class_division_path(@class_division.id))
    end
  end

  describe "PUT #publish" do
    it "publishes the bundle" do
      put :publish, params: { id: @bundle.id }
      @bundle.reload
      expect(@bundle.published).to be true
      expect(response).to redirect_to(admin_class_division_path(@bundle.class_division_id))
    end
  end
end
