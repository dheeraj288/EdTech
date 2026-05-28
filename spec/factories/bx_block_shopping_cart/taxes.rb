FactoryBot.define do
  factory :tax, class: 'BxBlockPayments::Tax' do
    tax { '10%' }
  end
end