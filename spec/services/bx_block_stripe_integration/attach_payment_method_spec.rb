require 'rails_helper'

RSpec.describe BxBlockStripeIntegration::AttachPaymentMethod, type: :service do
  let(:customer_stripe_id) { 'cus_test' }
  let(:payment_method_id) { 'pm_test' }

  describe '#call' do
    context 'when attaching a payment method is successful' do
      it 'attaches the payment method and returns success' do
        allow(Stripe::PaymentMethod).to receive(:attach).and_return(double(id: payment_method_id))

        service = BxBlockStripeIntegration::AttachPaymentMethod.new(customer_stripe_id, payment_method_id)
        result = service.call

        expect(result.first).to eq(true)
        expect(Stripe::PaymentMethod).to have_received(:attach).with(
          payment_method_id,
          { customer: customer_stripe_id }
        )
      end
    end

    context 'when Stripe raises an error' do
      it 'returns failure with the error message' do
        allow(Stripe::PaymentMethod).to receive(:attach).and_raise(Stripe::StripeError.new("Stripe error occurred"))

        service = BxBlockStripeIntegration::AttachPaymentMethod.new(customer_stripe_id, payment_method_id)
        result = service.call

        expect(result).to eq([false, "Stripe error occurred"])
      end
    end
  end
end
