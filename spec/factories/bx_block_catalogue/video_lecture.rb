FactoryBot.define do
  factory :video_lecture, class: 'BxBlockCatalogue::VideosLecture' do
    title { "Sample Video Lecture" }
    description { "This is a sample video lecture." }
    video { "https://example.com/sample_video.mp4" }
    association :subject_management
  end
end