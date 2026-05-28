# frozen_string_literal: true
require 'rails_helper'
RSpec.describe AccountBlock::Accounts::EmailConfirmationsController, type: :controller do
  before do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School1234", phone_number: "8785550965")
    @email_account =FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: false)
    @activated_email_account = create(:email_account, school_id: @school.id,activated: false,role_id: @role.id) 
    @token = BuilderJsonWebToken.encode(@email_account.id) 
    @activated_token = BuilderJsonWebToken.encode(@activated_email_account.id) 
  end

  describe 'GET #show' do
    context 'when the account is found and is already activated' do
      it 'returns a message indicating the account is already activated' do
        get :show, params: { id: @activated_token , token:  @token}
        expect(response.status).to eq(422)
        expect(JSON.parse(response.body)["errors"][0]["account"]).to eq("Account Not Found")
      end
      it 'returns a message indicating the account is already activated' do
        get :show, params: { id: @activated_token , token:  @activated_token}
        expect(response.status).to eq(200)
        expect(JSON.parse(response.body).keys).to eq(["data", "meta"])
      end
    end
  end
end
