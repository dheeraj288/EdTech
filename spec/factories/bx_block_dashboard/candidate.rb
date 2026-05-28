FactoryBot.define do
  factory :candidate, class: 'BxBlockDashboard::Candidate' do
    name { FFaker::Name.name }
    email { FFaker::Internet.email }
    address { FFaker::Address.street_address }
  end
end