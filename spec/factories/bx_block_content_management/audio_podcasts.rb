FactoryBot.define do
  factory :audio_podcast, class: 'BxBlockContentManagement::AudioPodcast' do
    heading { "Sample Podcast Heading" }

    # association :image, factory: :image
    # association :audio, factory: :audio
  end
end