FactoryBot.define do
  factory :bx_block_invoice_invoice, class: 'BxBlockInvoice::Invoice' do
    association :order, factory: :bx_block_invoice_order

    invoice_number { "123456" }
    invoice_date { Date.today }
  end
end