require 'rails_helper'

RSpec.describe BxBlockCategories::SubCategoriesController, type: :controller do
  let(:category) { BxBlockCategories::Category.create!(name: "test") }
  let(:sub_categories) { category.sub_categories.create!(name: FFaker::Name.name, parent_id: 1) }
  let(:student_role) { create(:role, name: "Student") }
  let(:teacher_role) { create(:role, name: "Teacher") }
  let(:school) { create(:school, name: "Standard Fort", phone_number: 6789012345) }

  let(:user) { create(:account, role_id: teacher_role.id, teacher_unique_id: "TE012", school_id: school.id) }

  let(:class_division) { create(:class_division, school_class_id: nil, account_id: teacher.id, division_name: "A", school_id: school.id) }

  let(:school_class) { create(:school_class, school_id: school.id, class_divisions: [class_division], class_number: 1) }

  let(:student_account) { create(:account, role_id: student_role.id, student_unique_id: "BGS", class_division_id: class_division.id, school_class_id: school_class.id, school_id: school.id) }

  let(:student_token) { BuilderJsonWebToken.encode(student_account.id) }

  let(:valid_attributes) do
    {
      categories: [{ name: category.name }],
      token: student_token
    }
  end

  let(:invalid_attributes) do
    {
      categories: [{ name: '' }],
      token: student_token
    }
  end

  let(:valid_category) { create(:category) }

  let(:valid_sub_category_attributes) do
    {
      sub_category: {
        name: "SubCategory 12"
      },
      parent_categories: [valid_category.id]
    }
  end
  let(:sub_category) { create(:sub_category, name: "Existing SubCategory", categories: [valid_category]) }
  let(:token) { BuilderJsonWebToken.encode(user.id) }
  let(:valid_attributes) do
    {
      sub_category: {
        name: "SubCategory 123"
      },
      parent_categories: [valid_category.id]
    }
  end
  let(:sub_category) { create(:sub_category, name: "Existing SubCategory", categories: [valid_category]) }
  let(:token) { BuilderJsonWebToken.encode user.id }

  before do
    request.headers['token'] = token
  end

 describe  'POST #create' do
    context 'with valid params' do
      it 'creates a new sub_category' do
        expect {
          post :create, params: valid_attributes
        }.to change(BxBlockCategories::SubCategory, :count).by(1)
    expect(response).to have_http_status(:created)
    expect(json_response.keys).to eq(["data"])
  end
end

context 'with invalid parent category ID' do
  it 'returns not found status 5' do
    post :create, params: { sub_category: { name: "SubCategory 190" }, parent_categories: [9999] }
    expect(response).to have_http_status(:not_found)
    expect(json_response['errors']).to include("Category ID 9999 not found")
  end
end

  end

  describe 'GET #show' do
    context 'when sub_category exists' do
      before { get :show, params: { id: sub_category.id } }
  it 'returns the sub_category' do
    expect(response).to have_http_status(:ok)
    expect(json_response["data"].keys).to eq(["id", "type", "attributes"])
  end
end

context 'when sub_category does not exist' do
  it 'returns not found status 1' do
    get :show, params: { id: 9999 }
    expect(response).to have_http_status(:not_found)
    expect(json_response['message']).to eq("SubCategory with id 9999 doesn't exists")
  end
end

  end

  describe 'GET #index' do
    context 'when sub_categories exist' do
      before { create_list(:sub_category, 3, categories: [valid_category]) }
  it 'returns all sub_categories' do
    get :index
    expect(response).to have_http_status(:ok)
    expect(json_response['data'].size).to eq(3)
  end
end

context 'when no sub_categories exist' do
  it 'returns not found status 2' do
    get :index
    expect(response).to have_http_status(:not_found)
    expect(json_response['message']).to eq("No data is present")
  end
end

context 'when filtering by category_id' do
  let!(:sub_category2) { create(:sub_category, categories: [valid_category]) }
  let!(:sub_category3) { create(:sub_category, categories: [valid_category]) }

  it 'returns sub_categories for a specific category' do
    get :index, params: { category_id: valid_category.id }
    expect(response).to have_http_status(:ok)
    expect(json_response['data'].size).to eq(2)
  end
end

  end

  describe 'PATCH #update' do
    context 'with valid params' do
      it 'updates the sub_category' do
        patch :update, params: { id: sub_category.id, sub_category: { name: "Updated SubCategory" } }
        expect(response).to have_http_status(:ok)
        expect(sub_category.reload.name).to eq("Updated SubCategory")
      end
    end
context 'with invalid params' do
  it 'returns unprocessable entity status' do
    patch :update, params: { id: sub_category.id, sub_category: { name: "" } }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)).to be_present
  end
end

  end

  describe 'DELETE #destroy' do
    context 'when sub_category exists' do
      before { sub_category }
  it 'destroys the sub_category' do
    expect {
      delete :destroy, params: { id: sub_category.id }
    }.to change(BxBlockCategories::SubCategory, :count).by(-1)

    expect(response).to have_http_status(:ok)
    expect(json_response['message']).to eq("sub category deleted successfully")
  end
end

context 'when sub_category does not exist' do
  it 'returns not found status 3' do
    delete :destroy, params: { id: 9999 }
    expect(response).to have_http_status(:not_found)
    expect(JSON.parse(response.body)).to be_present
  end
end

  end

  describe 'POST #update_user_sub_categories' do
it 'updates user sub_categories successfully' do
  post :update_user_sub_categories, params: { sub_categories_ids: [sub_category.id, sub_category.id] }
  expect(response).to have_http_status(:not_found)
  expect(json_response["errors"]).to eq("Sub Category ID  not found")
end

it 'returns error if some sub_categories are not found' do
  post :update_user_sub_categories, params: { sub_categories_ids: [9999] }
  expect(response).to have_http_status(:not_found)
  expect(json_response['errors']).to include("Sub Category ID 9999 not found")
end

  end

  private

  def json_response
    JSON.parse(response.body)
  end
end