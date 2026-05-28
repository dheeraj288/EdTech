FactoryBot.define do
  factory :audio, class: 'BxBlockContentManagement::Audio' do
    audio { Rack::Test::UploadedFile.new(Rails.root.join('spec/fixtures/file/sample.mp3'), 'audio/mpeg') }
    association :attached_item, factory: :video
    # association :attached_item, factory: :audio_podcast
  end
end