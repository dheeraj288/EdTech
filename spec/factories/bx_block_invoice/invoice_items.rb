FactoryBot.define do
  factory :bx_block_invoice_item, class: 'BxBlockInvoice::Item' do
    item_unit_price { 100 }
    association :order, factory: :bx_block_invoice_order
  end
end