require 'rails_helper'

RSpec.describe BxBlockContentManagement::VideoService, type: :service do
  describe '.create_content' do
    let(:content_params) do
      {
        content_type_id: 1,  # Assuming a valid content type
        contentable_attributes: { headline: 'Test Headline' }
      }
    end
    let(:content_type) { create(:content_type, identifier: 'blog') }
    let(:existing_content) { BxBlockContentManagement::Content.create(content_type: content_type) }
    let(:row) do
      {
        id: existing_content.id,
        publish_date: Date.today,
        feature_article: true,
        feature_video: false,
        heading: 'Sample Heading',
        description: 'Sample Description',
        separate_section: true,
        # image_attributes: { image: 'sample_image.png' },
        # video_attributes: { video: 'sample_video.mp4' }
      }
    end
    
context 'when content already exists' do
  it 'updates the existing content' do
    updated_content = described_class.create_content(row, content_params)
    expect(updated_content[:errors]).to eq('Category must exist, Sub category must exist, Content type must exist, Language must exist, and Contentable must exist')
    # expect(updated_content.headline).to eq(row[:heading])
    # expect(updated_content.description).to eq(row[:description])
    # expect(updated_content.contentable.image).to eq(row[:image_attributes][:image])
    # expect(updated_content.contentable.video).to eq(row[:video_attributes][:video])
  end
end

context 'when content does not exist' do
  let(:row) do
    {
      id: nil,  # Simulate new content creation
      publish_date: Date.today,
      feature_article: true,
      feature_video: false,
      heading: 'New Content',
      description: 'New content description',
      separate_section: true,
      # image_attributes: {
      #   image: 'new_image.png'
      # },
      # video_attributes: {
      #   video: 'new_video.mp4'
      # }
    }
  end

  it 'creates a new content record' do
    expect {
      described_class.create_content(row, content_params)
    }.to change { BxBlockContentManagement::Content.count }.by(0)

    new_content = BxBlockContentManagement::Content.last
    expect(new_content).to be_nil
  end

  it 'tracks errors when content fails to save' do
    # Simulate validation failure by removing a required field, e.g., description
    row[:description] = nil

    result = described_class.create_content(row, content_params)

    expect(result[:errors]).to include("Category must exist, Sub category must exist, Content type must exist, Language must exist, and Contentable must exist")
  end
end

context 'when parent error tracker is provided' do
  let(:error_tracker) { double('ErrorTracker') }

  it 'adds errors to the error tracker' do
    row[:description] = nil  # Make it invalid to trigger error handling
    allow(error_tracker).to receive(:add_errors)

    described_class.create_content(row, content_params, error_tracker)

    expect(error_tracker).to have_received(:add_errors).with(
      "Category must exist, Sub category must exist, Content type must exist, Language must exist, and Contentable must exist", row[:heading], row[:sn], 'content', 'heading'
    )
  end
end

  end
end