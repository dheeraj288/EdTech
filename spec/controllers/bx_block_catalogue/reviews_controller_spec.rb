require 'rails_helper'

RSpec.describe BxBlockCatalogue::ReviewsController, type: :controller do
before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
  end
  describe 'GET #index' do
    it 'returns a list of reviews' do
      get :index, params: {token: @teacher_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
    end
  end

  describe 'GET #create' do
    it 'creates a review with give params' do
      get :create, params: {token: @teacher_token, catalogue_id: nil, rating: 2, comment: "omment"}
      expect(response).to have_http_status(422)
      expect(response.body).to include("data")
    end

    it 'when invalid token is given' do
      get :create, params: {token: "1234", brand: {name: "test", currency: "INR"}}
      expect(response).to have_http_status(400)
      expect(response.body).to include("errors")
    end
  end
end
