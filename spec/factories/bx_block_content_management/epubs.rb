FactoryBot.define do
  factory :epub, class: 'BxBlockContentManagement::Epub' do
    heading { "Sample Epub Heading" }
    description { "Sample description" }
  end
end