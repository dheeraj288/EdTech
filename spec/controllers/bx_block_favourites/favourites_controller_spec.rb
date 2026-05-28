require 'rails_helper'

RSpec.describe BxBlockFavourites::FavouritesController, type: :controller do
  before(:each) do
    role = BxBlockRolesPermissions::Role.find_or_create_by(name: "group_admin")
    school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    @account = FactoryBot.create(:account, school_id: school.id, role_id: role.id, activated: true) 
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
        @token = BuilderJsonWebToken.encode(@account.id)

        @token1 = BuilderJsonWebToken.encode(-123)

    @favourite = BxBlockFavourites::Favourite.create(user_id: @teacher.id, favouriteable_id: @teacher.id, favouriteable_type:AccountBlock::Account)
  end

  describe 'GET #index' do
        context "when there are favourites" do
      it "returns a list of favourites" do
        get :index, params: {token: @token}
        data = JSON.parse(response.body)
        expect(response).to have_http_status(:ok)
        expect(data.keys).to eq(["data"]) 
      end

      it "filters by favouriteable_type if provided" do
        get :index, params: { favouriteable_type: @favourite.favouriteable_type, token: @token }
        data = JSON.parse(response.body)
        expect(response).to have_http_status(:ok)
        expect(data.keys).to eq(["data"]) 
      end
    end

    context 'when no favourites exist' do
       it "returns a not found error" do
        get :index ,params: {token: @token1}
        data = JSON.parse(response.body)
        expect(response).to have_http_status(:not_found)
        expect(data['errors']).to eq(["Record not found"])
      end
    end
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      let(:valid_params) do
        {
          data: {
            favouriteable_id: @teacher.id,
            favouriteable_type: @teacher.class.name
          }, 
          token:@teacher_token
        }
      end

      it 'creates a new favourite' do
        expect {
          post :create, params: valid_params
        }.to change(BxBlockFavourites::Favourite, :count).by(1)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("data")

      end
    end

    context "when favourite creation fails" do
      it "returns an error message" do
        post :create, params: { token: @token1, data: { favouriteable_id: nil, favouriteable_type: nil } }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).not_to be_empty
      end
    end
  end

  describe 'DELETE #destroy' do
    context 'when the favourite exists' do
      it 'destroys the favourite' do
        expect {
          delete :destroy, params: { id: @favourite.id, token:@teacher_token }
        }.to change(BxBlockFavourites::Favourite, :count).by(-1)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("message")

      end
    end

    context 'when the favourite does not exist' do
      it 'returns a not found error' do
        delete :destroy, params: { id: 0, token:@teacher_token}
        expect(response).to have_http_status(:not_found)
        expect(response.body).to include("errors")

      end
    end
  end
end
