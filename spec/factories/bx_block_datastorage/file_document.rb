FactoryBot.define do
  factory :file_document, class: 'BxBlockDatastorage::FileDocument' do
    title { "Sample Document Title" }
    description { "Sample Document Description" }
    document_type { "document" }

    trait :with_attachments do
      attachments { Rack::Test::UploadedFile.new(Rails.root.join('spec/support/sample.pdf'), 'application/pdf') }
    end
  end
end