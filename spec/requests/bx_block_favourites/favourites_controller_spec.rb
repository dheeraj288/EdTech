require 'rails_helper'

RSpec.describe BxBlockFavourites::FavouritesController, type: :controller do
  before do
    role = BxBlockRolesPermissions::Role.find_or_create_by(name: "group_admin")
    school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    @user = FactoryBot.create(:account, school_id: school.id, role_id: role.id, activated: true) 
    @token = BuilderJsonWebToken.encode(@user.id)
    @token1 = BuilderJsonWebToken.encode(-123)
    @favourite = BxBlockFavourites::Favourite.create!(favouriteable_id: @user.id, favouriteable_type:"AccountBlock::Account", user_id: @user.id)
  end
  describe "GET #index" do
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

    context "when there are no favourites" do
      it "returns a not found error" do
        get :index ,params: {token: @token1}
        data = JSON.parse(response.body)
        expect(response).to have_http_status(:not_found)
        expect(data['errors']).to eq(["Record not found"])
      end
    end
  end

  describe "POST #create" do
    context "when favourite is successfully created" do
      it "creates a new favourite and returns it with a success message" do
        post :create, params: {
          token: @token,
          data: {
            favouriteable_id: @favourite.id,
            favouriteable_type:  @favourite.favouriteable_type
          }
        }
        data = JSON.parse(response.body)

        expect(response).to have_http_status(:ok)
        expect(data["message"]).to eq("Favourite successfully created")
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
  context "when favourite is successfully destroyed" do
    it "deletes the favourite and returns success message" do
      delete :destroy, params: { id: @favourite.id , token: @token}
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["message"]).to eq("Destroy successfully")
    end
  end  
end
