FactoryBot.define do
  factory :image, class: 'BxBlockContentManagement::Image' do
    image { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/file/logo.jpeg'), 'image/jpeg') }
    association :attached_item, factory: :audio_podcast
  end
end