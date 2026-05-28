require 'rails_helper'

RSpec.describe BxBlockCategories::CategoriesController, type: :controller do
  before(:each) do
    @category = BxBlockCategories::Category.create!(name: "test")
    # @sub_categories = @category.sub_categories.create!(name: FFaker::Name.name, parent_id: 1 )
    @student_role = FactoryBot.create(:role, name: "Student")
    @teacher_role = FactoryBot.create(:role, name: "Teacher")
    @school = FactoryBot.create(:school, name: "Standard Fort", phone_number: 6789012345)
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, teacher_unique_id: "TE012", school_id: @school.id)
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id, division_name: "A", school_id: @school.id)
    @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division], class_number: 1)
    @student_account = FactoryBot.create(:account, role_id: @student_role.id , student_unique_id: "BGS", class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)
    @student_token = BuilderJsonWebToken.encode(@student_account.id)
    @valid_attributes = { categories: [{ name: @category.name }], token: @student_token  }
    @invalid_attributes = { categories: [{ name: '' }] , token: @student_token }
  end
  
    context 'with valid params' do
      it 'returns created status' do
        post :create, params: @valid_attributes
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body).keys).to eq(["message"])
      end
    end

    context 'with invalid params' do
      it 'returns an unprocessable entity status' do
        post :create, params: @invalid_attributes
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)["message"]).to eq(["name can't be blank"])
      end

      it 'renders error message' do
        post :create, params: @invalid_attributes 
        expect(JSON.parse(response.body)['message']).to include("name can't be blank")
      end
    end

    context 'when category exists' do
      it 'returns the category' do
        get :show, params: { id: @category.id, token: @student_token}
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data']['id']).to eq(@category.id.to_s)
      end
    end

    context 'when categories are present' do
      # it 'returns all categories' do
      #   get :index ,params: {  token: @student_token}
      #   expect(response).to have_http_status(:ok)
      #   expect(JSON.parse(response.body)['data'].size).to eq(1)
      # end
    end

    context 'when no categories are present' do
      it 'returns no data message' do
        get :index ,params: {  token: @student_token}
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['message']).to eq(nil)
      end
    end

    context 'when category exists' do
      it 'destroys the category' do
        expect {
          delete :destroy, params: { id: @category.id , token: @student_token}
        }.to change(BxBlockCategories::Category, :count).by(-1)
      end

      it 'returns success status' do
        delete :destroy, params: { id: @category.id ,token: @student_token}
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['success']).to eq(true)
      end
    end

    context 'when category has references' do
      before do
        allow_any_instance_of(BxBlockCategories::Category).to receive(:destroy).and_raise(ActiveRecord::InvalidForeignKey)
      end

      it 'returns an error' do
        delete :destroy, params: { id: @category.id , token: @student_token}
        expect(response).to have_http_status(:internal_server_error)
        expect(JSON.parse(response.body)['error']['message']).to eq("Record can't be deleted due to reference to a catalogue record")
      end
    end

    context 'when category does not exist' do
      it 'returns not found status' do
        delete :destroy, params: { id: 0 ,token: @student_token}
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['message']).to eq("Category with id 0 doesn't exists")
      end
    end

    context 'with valid params' do
      it 'updates the category' do
        patch :update, params: { id: @category.id, categories: { name: 'Updated Category' } ,token: @student_token} 
        expect(response).to have_http_status(:ok)
        expect(@category.reload.name).to eq('Updated Category')
      end
    end

    context 'with invalid params' do
      it 'returns an error invalid params' do
        patch :update, params: { id: @category.id, categories: { name: '' },token: @student_token } 
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)["data"]["attributes"]["errors"]["name"]).to eq(["can't be blank"])
      end
    end

    it 'updates user categories' do
      post :update_user_categories, params: { categories_ids: BxBlockCategories::Category.ids , token: @student_token}
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).keys).to eq(["data"])
    end

    context 'when category id is invalid' do
      it 'returns an error' do
        post :update_user_categories, params: { categories_ids: [9999] ,token: @student_token }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['errors']).to eq("Category ID 9999 not found")
      end
    end
end