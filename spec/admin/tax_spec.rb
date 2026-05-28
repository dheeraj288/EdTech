require 'rails_helper'
require 'spec_helper'

include Warden::Test::Helpers
RSpec.describe Admin::TaxPercentagesController, type: :controller do
  include Devise::Test::ControllerHelpers
  render_views

  before(:each) do
    @admin = AdminUser.find_or_create_by(email: "superadmin@example.com")
    @admin.role = "super_admin"
    @admin.password = "password"
    @admin.save
    sign_in @admin
    BxBlockPayments::Tax.delete_all
    @tax = BxBlockPayments::Tax.create!(tax: '18')
  end

  describe "get#index" do
    it "return tax" do
      get :index
      response_body = response.body
      expect(response_body['tax']).to eq('tax')
      expect(response).to have_http_status(200)
    end
  end

  describe "get#create" do
    it "create new tax" do
      post :new, params: {tax: "18"}
      res_body = response.body
      expect(res_body['tax']).to eq('tax')
      expect(response).to have_http_status(200)
    end
  end

  describe "get#show" do
    it "return specific tax" do
      get :show, params: {id: @tax.id}
      response_body = response.body
      expect(response_body["tax"]).to eq("tax")
      expect(response).to have_http_status(200)
    end
  end

  describe "delete#destroy" do
    it "destroy record" do
      delete :destroy, params:{id: @tax.id}
      expect(BxBlockPayments::Tax.exists?(@tax.id)).to be_falsey
      expect(response).to have_http_status(302)
    end
  end

end