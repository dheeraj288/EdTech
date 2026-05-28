require 'rails_helper'
RSpec.describe BxBlockPayments::PayuController, type: :controller do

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
    @student_token = BuilderJsonWebToken.encode(@student_account.id)
    @my_order = FactoryBot.create(:order, account_id: @student_account.id, status: "created", amount: 1000, razorpay_order_id: "123_Test_Order",payment_hash: "8928d1b55573cc1a82fc67d9eec0d520ccee7bcc07e38669a552b2e893c176198e94d11b0b4af2a31c16a29b2fce29ba60dc08477324ca8507458b2c7228b159")
    key = ENV['PAYU_MERCHANT_KEY'] 
    salt = ENV['PAYU_MERCHANT_KEY']
    status = "success"
    email = @my_order.account.guardian_email
    first_name = @my_order.account.first_name
    amount = sprintf('%.2f',@my_order.total.to_s)
    productinfo = @my_order.id
    txnid = @my_order.razorpay_order_id
    hash_string = "#{salt}|#{status}|||||||||||#{email}|#{first_name}|#{productinfo}|#{amount}|#{txnid}|#{key}"
    @hash_string1 =OpenSSL::Digest::SHA512.hexdigest(hash_string)
    
  end

  describe "payu success callback " do
    it 'success callback' do
      post :success, params: { hash: @hash_string1 , mode:"card", productinfo: "#{@my_order.id}"}
      expect(response.body).to include("message")
      expect(response.body).to include("order")
      expect(response).to have_http_status(200)
    end
  end

  describe "payu failure callback " do
    it 'failure callback' do
      post :failure, params: { productinfo: @my_order.id}
      expect(response.body).to include("message")
      expect(response.body).to include("order_status")
      expect(response).to have_http_status(200)
    end
  end  
end