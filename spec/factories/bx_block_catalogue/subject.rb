FactoryBot.define do
  factory :subject, class: 'BxBlockCatalogue::Subject' do
    subject_name {FFaker::Name.name }
    after(:build) do |subject|
      subject.image.attach(
        io: File.open(Rails.root.join('spec', 'fixtures', 'file', 'logo.jpeg')),
        filename: 'sample_image.jpeg',
        content_type: 'image/jpeg'
      )
    end
	end
end
