FactoryBot.define do
  factory :bank_detail, class: 'BxBlockKnowyourcustomerkycverification2::BankDetail' do
  	account_number { '1234567890' }
  	confirm_account_number { '1234567890' }
  	account_holder_name { 'John Deo' }
  	ifsc_code { 'IFSC1234567' }
  	pan_number { 'ABCDE1234F'} 
  	phone_number { '9876543210' }
  	email { FFaker::Internet.email }
    
  end
end
