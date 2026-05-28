# spec/controllers/bx_block_splitpayments/splitpayments_controller_spec.rb

require 'rails_helper'

RSpec.describe BxBlockSplitpayments::SplitpaymentsController, type: :controller do
 before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
  end

  describe 'POST #split_payment' do
    

    context 'when order is already split' do
      it 'returns the order details without further processing' do
        order = BxBlockShoppingCart::Order.find_or_create_by(customer_id: @teacher.id, is_split: true, split_detail: "text")

        post :split_payment, params: { order_id: order.id }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("order_detail")
      end
    end

    context 'when order is not split' do
      it 'returns the order details without further processing' do
        order = BxBlockShoppingCart::Order.find_or_create_by(customer_id: @teacher.id, is_split: false, split_detail: "text1")

        post :split_payment, params: { order_id: order.id }

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("order_detail")
        expect(response.body).to include("message")
      end
    end

  end
end
