FactoryBot.define do
  factory :dashboard_guest, class: 'BxBlockDashboardguests::DashboardGuest' do
    association :company, factory: :company
    invest_amount { 5000 }
    date_of_invest { '2023-01-01' }
  end
end