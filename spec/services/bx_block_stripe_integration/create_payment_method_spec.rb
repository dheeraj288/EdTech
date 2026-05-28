require 'rails_helper'

RSpec.describe BxBlockStripeIntegration::CreatePaymentMethod, type: :service do
  let(:valid_card_details) do
    {
      number: '4242424242424242',
      exp_month: 12,
      exp_year: 2025,
      cvc: '123'
    }
  end

  let(:invalid_card_details) do
    {
      number: '4242424242424242',
      exp_month: 12,
      exp_year: 2025,
      cvc: nil
    }
  end

  describe '#call' do
    context 'when CVC is invalid' do
      it 'returns failure with an error message' do
        service = BxBlockStripeIntegration::CreatePaymentMethod.new(invalid_card_details)
        result = service.call

        expect(result).to eq([false, "cvc is invalid"])
      end
    end

    context 'when Stripe raises an error' do
      it 'returns failure with the error message' do
        allow(Stripe::PaymentMethod).to receive(:create).and_raise(Stripe::StripeError.new("Stripe error occurred"))

        service = BxBlockStripeIntegration::CreatePaymentMethod.new(valid_card_details)
        result = service.call

        expect(result).to eq([false, "Stripe error occurred"])
      end
    end
  end
end
