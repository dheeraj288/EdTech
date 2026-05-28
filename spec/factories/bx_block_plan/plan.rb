FactoryBot.define do
  factory :plan, class: 'BxBlockPlan::Plan' do
    sequence(:name) { |n| "Plan #{n}" }
    duration { '3 Months' }
  end
end