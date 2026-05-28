# spec/controllers/bx_block_stripe_integration/payment_methods_controller_spec.rb

require 'rails_helper'

RSpec.describe BxBlockStripeIntegration::PaymentMethodsController, type: :controller do
  before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id, stripe_id:"123qwer4")
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
  end
  let(:valid_payment_method_params) do
    {
      payment_method: {
        number: '4242424242424242',
        exp_month: '12',
        exp_year: '2025',
        cvc: '123'
      }
    }
  end

  describe 'GET #index' do
    context 'when stripe customer exists' do
        let(:stripe_payment_method_1) { double('Stripe::PaymentMethod', id: 'pm_test1', card: { brand: 'Visa', last4: '4242' }) }
      let(:stripe_payment_method_2) { double('Stripe::PaymentMethod', id: 'pm_test2', card: { brand: 'Mastercard', last4: '5555' }) }

      let(:stripe_payment_methods_response) do
        double(
          'Stripe::PaymentMethodList',
          data: [stripe_payment_method_1, stripe_payment_method_2],
          each: [stripe_payment_method_1, stripe_payment_method_2].each
        )
      end
      it 'returns payment methods successfully' do
        allow(Stripe::PaymentMethod).to receive(:list).and_return(stripe_payment_methods_response)

        get :index, params: valid_payment_method_params.merge(token: @teacher_token)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("data")
      end
    end

     context 'when Stripe raises an error' do
      it 'returns an error message' do
        allow(Stripe::PaymentMethod).to receive(:list).and_raise(Stripe::StripeError.new('Stripe error'))

        get :index, params: {token: @teacher_token}
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("errors")
      end

      it 'returns an error when wrong token provided' do
        get :index
        expect(response).to have_http_status(400)
        expect(response.body).to include("errors")
      end
    end
  end
end
