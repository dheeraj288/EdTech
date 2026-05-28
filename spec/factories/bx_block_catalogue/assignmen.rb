FactoryBot.define do
  factory :assignment, class: 'BxBlockCatalogue::Assignment' do
    title { "Sample Assignment" }
    description { "This is a sample assignment." }
    association :subject_management

    after(:build) do |assignment|
      assignment.assignment.attach(io: File.open(Rails.root.join('spec', 'fixtures', 'file', 'logo.pdf')), filename: 'sample.pdf', content_type: 'application/pdf')
      assignment.thumbnail.attach(io: File.open(Rails.root.join('spec', 'fixtures', 'file', 'logo.jpeg')), filename: 'thumbnail.jpeg', content_type: 'image/jpeg')
    end
  end
end