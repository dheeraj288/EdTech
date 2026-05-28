FactoryBot.define do
  factory :company, class: 'BxBlockDashboardguests::Company' do
    company_name { FFaker::Name.name }
    company_holder { FFaker::Name.name }
  end
end