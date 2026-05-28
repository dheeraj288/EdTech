FactoryBot.define do
  factory :coupon_code, class: 'BxBlockCouponCg::CouponCode' do
    title { "Sample Coupon" }
    description { "Sample description" }
    code { "DISCOUNT#{SecureRandom.hex(4)}" } # Ensure the code is unique
    discount_type { "percentage" }
    discount { 10 }
    valid_from { Date.today }
    valid_to { Date.today + 1.month }
    min_cart_value { 100 }
    max_cart_value { 1000 }
  end
end
