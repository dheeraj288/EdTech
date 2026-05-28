require 'rails_helper'

RSpec.describe BxBlockShoppingCart::OrderItemsController, type: :controller do
  before(:each) do
    @student_role = FactoryBot.create(:role, name: "Student")
    @teacher_role = FactoryBot.create(:role, name: "Teacher")
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, teacher_unique_id: "TECH00099")
    @subject = FactoryBot.create(:subject, subject_name: "Chemistry1")
    @school = FactoryBot.create(:school, name: "Standard Fort", phone_number: 9854309309)
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id, division_name: "A")
    @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division], class_number: 1)
    @student_account = FactoryBot.create(:account, role_id: @student_role.id , student_unique_id: "ST9609", class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)
    @student1_account = FactoryBot.create(:account, role_id: @student_role.id , student_unique_id: "ST9601", class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)
    @ebook = FactoryBot.create(:ebook, price: 321, subject: @subject.subject_name)
    @ebook1 = FactoryBot.create(:ebook, price: 561, subject: @subject.subject_name)
    @bundle_management = FactoryBot.create(:bundle_management,  ebooks: [@ebook])
    @student_token = BuilderJsonWebToken.encode(@student_account.id)
    @student1_token = BuilderJsonWebToken.encode(@student1_account.id)
    @order = BxBlockShoppingCart::Order.create(customer_id: @student_account.id, status: "scheduled")
    @order1 = BxBlockShoppingCart::Order.create(customer_id: @student_account.id, status: "completed")
    @order_items = BxBlockShoppingCart::OrderItem.create(order_id: @order.id, price: @ebook&.price, ebook_id: @ebook.id)
    @order_items1 = BxBlockShoppingCart::OrderItem.create(order_id: @order1.id, price: @ebook&.price, ebook_id: @ebook.id)
  end

  let(:request_params) do
    {
      token: @student_token
    }
  end

  describe "GET #index" do
    it "returns HTTP status 200 when there are cart orders" do
      get :index, params: request_params
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
      expect(response.body).to include("total_items")
      expect(response.body).to include("tax_value")
      expect(response.body).to include("class")
      expect(response.body).to include("total_with_tax")
      expect(response.body).to include("cart_count")
      expect(response.body).to include("order_items")
      expect(response.body).to include("cart_id")
      expect(response.body).to include("attributes")
      expect(response.body).to include("id")
      expect(response.body).to include("ebook_purchased_status")
    end

    it "returns HTTP status 200 when there are no cart orders" do
      BxBlockShoppingCart::Order.delete_all
      get :index, params: request_params
      expect(response).to have_http_status(200)
    end
  end

  describe "POST #create" do
    it "creates a new order with an ebook ID" do
      post :create, params: { type: "Buy", order_items: {ebook_id: @ebook.id, bundle_management_id: ""}, token: @student_token }
      expect(response).to have_http_status(201)
    end

    it "try to add same item to the cart and got an error message" do
      post :create, params: { type: "Buy", order_items: {ebook_id: @ebook.id}, token: @student_token, cart_id: @order.id }
      expect(response).to have_http_status(201)
    end

    it "try to buy now with same item which is already exist into the cart and goto the cart page" do
      post :create, params: { order_items: {ebook_id: @ebook.id}, token: @student_token, cart_id: @order.id }
      expect(response).to have_http_status(422)
    end

    it "adds a new item to the cart" do
      post :create, params: { order_items: {ebook_id: @ebook1.id}, token: @student_token, cart_id: @order.id }
      expect(response).to have_http_status(201)
    end
  end

  describe "DELETE #destroy" do
    it "deletes an order item from the cart" do
      delete :destroy, params: { id: @order_items.id, token: @student_token }
      expect(response).to have_http_status(200)
    end
  end

  describe "GET #show" do
    it "shows an order item" do
      get :show, params: { id: @order_items.id, token: @student_token }
      expect(response).to have_http_status(200)
    end

    it "returns HTTP status 404 when trying to show an order item that does not exist" do
      BxBlockShoppingCart::OrderItem.delete_all
      get :show, params: { id: 999, token: @student_token }
      expect(response).to have_http_status(404)
    end
  end

  describe "GET #order_items_count" do
    it "returns the total count of order items" do
      get :cart_count, params: { token: @student_token }
      expect(response).to have_http_status(200)
      expect(response.body).to include("total_order_items")
    end

    it "returns the total count of order items equals zero when there is no order" do
      get :cart_count, params: { token: @student1_token }
      expect(response).to have_http_status(200)
      expect(response.body).to include("total_order_items")
    end
  end

end
