FactoryBot.define do
  factory :content_text, class: 'BxBlockContentManagement::ContentText' do
    headline { "Sample Headline" }
    content { "Sample Content" }
  end
end