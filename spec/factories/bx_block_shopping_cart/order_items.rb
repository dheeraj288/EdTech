FactoryBot.define do
  factory :order_item, class: 'BxBlockShoppingCart::OrderItem' do
    association :order, factory: :order
    association :ebook, factory: :ebook
    price { '100' }
    ebook_id { 1 }
  end
end