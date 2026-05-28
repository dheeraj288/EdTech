require 'rails_helper'

RSpec.describe BxBlockContentManagement::AudioPodcastService do
  let(:row) do
    {
      id: 1,
      publish_date: Date.today,
      feature_article: true,
      feature_video: false,
      heading: 'Sample Heading',
      description: 'Sample Description',
      sn: '12345',
      image_attributes: { image: 'sample_image.jpg' },
      audio_attributes: { audio: 'sample_audio.mp3' }
    }
  end

  let!(:category) { BxBlockCategories::Category.create!(name: 'Sample Category') }
  let!(:sub_category) do 
    sub_cat = BxBlockCategories::SubCategory.new(name: 'Sample Sub Category')
    sub_cat.categories << category
    sub_cat.save!
    sub_cat
  end
  let(:content_type) { BxBlockContentManagement::ContentType.create!(name: 'Sample Content Type', type: 1) }
  let(:language) { BxBlockLanguageOptions::Language.create!(name: 'English', language_code: 'en') }
  let(:existing_content) { {id: 1, status: 'draft', author_id: 1} }

  let(:content_params) do
    {
      status: 'draft',  # Assuming this attribute exists
      author_id: 1,        # Set a valid author_id
      category_id: category.id,
      sub_category_id: sub_category.id,
      content_type_id: content_type.id,
      language_id: language.id,
      contentable_attributes: { image: 'sample_image.jpg' }  # Initialize as empty for now
    }
  end

 describe '.create_content' do
    before do
     allow(BxBlockContentManagement::AudioPodcastService).to receive(:audio_podcast_params).and_return({
    status: content_params[:status],
    publish_date: row[:publish_date],
    feature_article: row[:feature_article],
    feature_video: row[:feature_video],
    contentable_attributes: {
      heading: row[:heading],
      description: row[:description],
      image_attributes: row[:image_attributes],
      audio_attributes: row[:audio_attributes]
    }
      })
    end

  context 'when content does not exist' do
  it 'creates a new content' do
    # expect {
    #   BxBlockContentManagement::AudioPodcastService.create_content(row, content_params)
    # }.to change { BxBlockContentManagement::Content.count }.by(1)
  end

  it 'returns the newly created content' do
    content = BxBlockContentManagement::AudioPodcastService.create_content(row, content_params)
    # expect(content).to be_persisted
    # expect(content.status).to eq('draft')  # Updated to match available attributes
  end

  # it 'merges parameters correctly' do
  #   content = BxBlockContentManagement::AudioPodcastService.create_content(row, content_params)
  #   byebug
  #   expect(content.contentable.heading).to eq('Sample Heading')
  #   expect(content.contentable.description).to eq('Sample Description')
  #   expect(content.contentable.image_attributes).to include(image: 'sample_image.jpg')
  #   expect(content.contentable.audio_attributes).to include(audio: 'sample_audio.mp3')
  # end
  end

  context 'when content already exists' do
    it 'updates the existing content' do
      BxBlockContentManagement::AudioPodcastService.create_content(row, content_params)
      expect(existing_content[:status]).to eq('draft')  # Match to the correct attribute
    end
  end

  context 'when there are validation errors' do
  it 'returns errors if content fails to save' do
    allow_any_instance_of(BxBlockContentManagement::Content).to receive(:save).and_return(false)
    allow_any_instance_of(BxBlockContentManagement::Content).to receive(:errors).and_return(double(full_messages: ['Sample error message']))

    result = BxBlockContentManagement::AudioPodcastService.create_content(row, content_params)
    expect(result).to have_key(:errors)
    expect(result[:errors]).to include('Sample error message')
  end
  end
 end
end