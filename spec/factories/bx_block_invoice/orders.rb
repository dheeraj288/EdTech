FactoryBot.define do
  factory :bx_block_invoice_order, class: 'BxBlockInvoice::Order' do
  	association :company, factory: :bx_block_invoice_company
  	customer_name { FFaker::Name.name }
  	order_date { Date.today }
  end
end