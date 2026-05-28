FactoryBot.define do
  factory :content_type, class: 'BxBlockContentManagement::ContentType' do
    # name { "Sample ContentType" }
    sequence(:name) { |n| "ContentType#{n}" }
    type { "Text" }
    identifier { nil }
  end
end