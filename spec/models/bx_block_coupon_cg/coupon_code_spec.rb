require 'rails_helper'

RSpec.describe BxBlockCouponCg::CouponCode, type: :model do
  let(:valid_attributes) do
    {
      title: "Discount Coupon",
      description: "Get 10% off",
      code: "SAVE10",
      discount_type: BxBlockCouponCg::CouponCode::DISCOUNT_TYPE[:percentage],
      min_cart_value: 100,
      max_cart_value: 50_000,
      discount: 5000
    }
  end

  subject { described_class.new(valid_attributes) }

  describe "Validations" do
    it { should validate_presence_of(:title) }
    it { should validate_length_of(:title).is_at_most(50) }
    it { should validate_length_of(:description).is_at_most(200) }
    it { should validate_presence_of(:code) }
    it { should validate_length_of(:code).is_at_most(50) }
    it { should validate_uniqueness_of(:code) }

    context 'when validating min_cart_value' do
      it 'is invalid when min_cart_value is negative' do
        subject.min_cart_value = -1
        expect(subject.valid?).to be_falsey
        expect(subject.errors[:min_cart_value]).to include("Can't be less than zero")
      end

      it 'is valid when min_cart_value is zero' do
        subject.min_cart_value = 0
        expect(subject.valid?).to be_truthy
      end
    end

    context 'when validating max_cart_value' do
      it 'is invalid when max_cart_value exceeds the maximum allowed' do
        subject.max_cart_value = 150_000
        expect(subject.valid?).to be_falsey
        expect(subject.errors[:max_cart_value]).to include("Can't be more than #{BxBlockCouponCg::CouponCode::MAX_CART_VALUE}")
      end

      it 'is valid when max_cart_value is within the limit' do
        subject.max_cart_value = 100_000
        expect(subject.valid?).to be_truthy
      end
    end

    context 'when validating discount' do
      it 'is invalid when discount is negative' do
        subject.discount = -1
        expect(subject.valid?).to be_falsey
        expect(subject.errors[:discount]).to include('Discount value is out of bounds')
      end

      it 'is invalid when discount exceeds the maximum allowed' do
        subject.discount = 150_000
        expect(subject.valid?).to be_falsey
        expect(subject.errors[:discount]).to include('Discount value is out of bounds')
      end

      it 'is valid when discount is within the limits' do
        subject.discount = 50_000
        expect(subject.valid?).to be_truthy
      end
    end
  end

  describe 'validations for min_cart_value' do
    it 'is invalid if min_cart_value is negative' do
      subject.min_cart_value = -1
      expect(subject).not_to be_valid
      expect(subject.errors[:min_cart_value]).to include("Can't be less than zero")
    end
  end

  describe 'validations for max_cart_value' do
    it 'is invalid if max_cart_value is greater than MAX_CART_VALUE' do
      subject.max_cart_value = 101_000
      expect(subject).not_to be_valid
      expect(subject.errors[:max_cart_value]).to include("Can't be more than #{BxBlockCouponCg::CouponCode::MAX_CART_VALUE}")
    end
  end

  describe 'validations for discount' do
    it 'is invalid if discount is negative' do
      subject.discount = -1
      expect(subject).not_to be_valid
      expect(subject.errors[:discount]).to include('Discount value is out of bounds')
    end

    it 'is invalid if discount is greater than MAX_DISCOUNT_VALUE' do
      subject.discount = 101_000
      expect(subject).not_to be_valid
      expect(subject.errors[:discount]).to include('Discount value is out of bounds')
    end
  end
end
