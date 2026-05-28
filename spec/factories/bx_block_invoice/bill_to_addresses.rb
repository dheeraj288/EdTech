FactoryBot.define do
  factory :bx_block_invoice_bill_to_address, class: 'BxBlockInvoice::BillToAddress' do
    # order_id { nil }
    association :order, factory: :bx_block_invoice_order

    company_name { "sample company" }
    address { "123 sample street" }
    city { "sample city" }
    zip_code { "12345" }
    phone_number { FFaker::PhoneNumber.phone_number }
    email { FFaker::Internet.email }

    # trait :with_order do
    #   association :order, factory: :bx_block_invoice_order
    # end
  end
end