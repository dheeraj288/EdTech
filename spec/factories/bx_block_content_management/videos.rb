FactoryBot.define do
  factory :video, class: 'BxBlockContentManagement::Video' do
    video { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/file/sample_video.mp4'), 'audio/mp4') }
  end
end