FactoryBot.define do
  factory :bx_block_invoice_company, class: 'BxBlockInvoice::Company' do
    address { "123 Main str" }
    city { "Cityville" }
    zip_code { "12345" }
    phone_number {FFaker::PhoneNumber.phone_number}
  end
end