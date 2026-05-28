FactoryBot.define do
  factory :test, class: 'BxBlockContentManagement::Test' do
    headline { "Sample LiveStream Heading" }
    description { "Sample Test Description" }
  end
end