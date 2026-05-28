require 'rails_helper'

RSpec.describe BxBlockOrderManagement::OrdersController, type: :controller do
  before(:each) do
    @student_role = FactoryBot.create(:role, name: "Student")
    @teacher_role = FactoryBot.create(:role, name: "Teacher")
    @publisher_role = FactoryBot.create(:role, name: "Publisher")
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, teacher_unique_id: "TECH00099")
    @publisher = FactoryBot.create(:account, role_id: @publisher_role.id, publication_house_name: "PUB1")
    @school = FactoryBot.create(:school, name: "Standard Fort", phone_number: 9854309309)
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id, division_name: "A")
    @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division], class_number: 1)
    @student_account = FactoryBot.create(:account, role_id: @student_role.id , student_unique_id: "ST9609", class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)
    @account = FactoryBot.create(:account, role_id: @student_role.id , student_unique_id: "ST9608", class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)
    @token = BuilderJsonWebToken.encode(@account.id)
    @ebook = FactoryBot.create(:ebook, publisher: @publisher.publication_house_name)
    @bundle_management = FactoryBot.create(:bundle_management,  ebooks: [@ebook])
    @student_token = BuilderJsonWebToken.encode(@student_account.id)
    @order =  BxBlockOrderManagement::Order.create(account_id: @student_account.id, status: "created")
    @my_order = FactoryBot.create(:order, account_id: @student_account.id, status: "created" )
    @order_items = BxBlockOrderManagement::OrderItem.create(order_management_order_id: @my_order.id, unit_price: 300, ebook_id: @ebook.id, bundle_management_id: @bundle_management.id)
    @order_items1 = BxBlockOrderManagement::OrderItem.create(order_management_order_id: @my_order.id, unit_price: 300, bundle_management_id: @bundle_management.id)
    @shopping_cart_order = BxBlockShoppingCart::Order.create(customer_id: @student_account.id, status: "scheduled", total_fees: "300")
    @shopping_cart_order_items = BxBlockShoppingCart::OrderItem.create(order_id: @order.id, price: @ebook&.price, ebook_id: @ebook.id, bundle_management_id: @bundle_management.id)
    @shopping_cart_order.order_items.create(ebook_id: @ebook.id, bundle_management_id: @bundle_management.id)
  end

  let(:request_params) do
    {
      token: @student_token
    }
  end
  describe "GET #show" do

    it "returns JSON with the order details when the order exists and belongs to the current user" do
      get :show, params: { id: @my_order.id , token: @student_token }
      expect(response).to have_http_status(200)
      expect(response.body).to include("invoice_pdf")
      expect(response.body).to include("payment_method")
      expect(response.body).to include("order_date")
      expect(response.body).to include("razorpay_order_id")
      expect(response.body).to include("invoice_number")
      expect(response.body).to include("tax_value")
      expect(response.body).to include("tax_percentage")
      expect(response.body).to include("sub_total")
    end
    
    it "returns a 404 status code and an error message when the order does not exist or does not belong to the current user" do

      get :show, params: { id: 999 }.merge(request_params)
      expect(response).to have_http_status(404)
      parsed_response = JSON.parse(response.body)
      expect(parsed_response['message']).to eq('Order ID does not exist (or) Order Id does not belong to the current user')
    end
  end

  describe "order creation " do
    it 'creates a new order with shopping_cart_order_id' do
      post :create, params: { shopping_cart_order_id: @shopping_cart_order.id, token: @student_token }
      expect(response).to have_http_status(200)
    end

    it 'creates a new order without ebook_id' do
      post :create, params: { token: @student_token }
      expect(response).to have_http_status(422)
    end

    it 'creates a razorpay order' do
      post :create, params: { shopping_cart_order_id: @shopping_cart_order.id, token: @student_token, amount: '200', total: '200'  }
      expect(response).to have_http_status(200)
      @orderr = BxBlockOrderManagement::Order.find_by(shopping_cart_order_id: @shopping_cart_order.id, account_id: @student_account.id )
      expect(@orderr.order_date).not_to be_nil
      expect(response.body).to include("key")
      expect(response.body).to include("txnid")
      expect(response.body).to include("amount")
      expect(response.body).to include("hash")
      expect(response.body).to include("firstname")
      expect(response.body).to include("email")
    end

    it 'creates a payu order' do
      @order_items.delete
      @order_items1.delete
      @order.delete
      @my_order.delete
      @shopping_cart_order.update(total_fees: 0)
      post :create, params: { shopping_cart_order_id: @shopping_cart_order.id, token: @student_token, amount: '200', total: 0  }
      expect(response).to have_http_status(200)
    end


    it "order creation for bundle_management when valid id is given" do
      BxBlockOrderManagement::Order.destroy_all
      post :create, params: { bundle_management_id: @bundle_management.id, token: @student_token, type: "bundle"}
      expect(response.body).to include("key")
      expect(response.body).to include("txnid")
      expect(response.body).to include("amount")
      expect(response.body).to include("hash")
      expect(response.body).to include("firstname")
      expect(response.body).to include("email")
      res = JSON.parse(response.body)
      expect(res["surl"]) == ("/bx_block_payments/payu/success")
      expect(response).to have_http_status(200)
    end

    context "Zero handle" do
    it "order creation for handle zero total order" do
      post :create, params: { bundle_management_id: @bundle_management.id, token: @student_token, type: "bundle"}
      res = JSON.parse(response.body)
      expect(res["message"]) == ("No items to buy!")
    end
  end
    

    it "order creation for bundle_management when invalid params is sent" do
      post :create, params: {bundle_management_id: @bundle_management.id, token: @student_token, type: "zyx"}
      res = JSON.parse(response.body)
      expect(res["errors"]).to eq("Please provide valid parameters")
      expect(response).to have_http_status(400)
    end
  end

  describe "GET #index" do
    it "returns JSON all orders" do
      get :index, params: request_params
      expect(response).to have_http_status(200)      
      expect(response.body).to include("invoice_pdf")
      expect(response).to have_http_status(200)
      expect(response.body).to include("payment_method")
      expect(response.body).to include("order_date")
      expect(response.body).to include("razorpay_order_id")
      expect(response.body).to include("invoice_number")
    end
    it "returns a 404 status code and a message when there are no orders" do
      get :index, params: {token: @token}
      expect(response).to have_http_status(404)
    end
  end

  

  describe "add order items" do
    it 'when add ebook item in cart' do
      post :add_order_items, params: {order_id:  @order.id, order_items: { ebook_id: @ebook.id}, token: @student_token}
      expect(response).to have_http_status(200)
    end

    it 'when ebook is not found' do
      post :add_order_items, params: {order_id:  @order.id, order_items: { ebook_id: 0}, token: @student_token}
      expect(response).to have_http_status(422)
    end

    it 'when ebook is nil' do
      post :add_order_items, params: {order_id:  @order.id, order_items: { ebook_id: nil}, token: @student_token}
      expect(response).to have_http_status(422)
    end

    it 'when add bundle_management_id item in cart' do
      post :add_order_items, params: {order_id:  @order.id, order_items: { bundle_management_id: @bundle_management.id}, token: @student_token}
      expect(response).to have_http_status(200)
    end

    it 'when bundle management is not found' do
      post :add_order_items, params: {order_id:  @order.id, order_items: { bundle_management_id: 0}, token: @student_token}
      expect(response).to have_http_status(422)
    end

    it 'when bundle_management is nil' do
      post :add_order_items, params: {order_id:  @order.id, order_items: { bundle_management_id: nil}, token: @student_token}
      expect(response).to have_http_status(422)
    end

    it 'when order is not found' do
      post :add_order_items, params: { order_items: { bundle_management_id: @bundle_management.id}, token: @student_token}
      expect(response).to have_http_status(404)
    end

    it 'when order status is not in cart or created' do
      order = BxBlockOrderManagement::Order.create(account_id: @student_account.id, status: "delivered")
      order.update(status: "delivered")
      order.save
      post :add_order_items, params: {order_id:  order.id, order_items: { bundle_management_id: nil},  token: @student_token}
      expect(response).to have_http_status(422)
    end
  end
end