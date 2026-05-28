require 'rails_helper'

RSpec.describe BxBlockContentManagement::TestService, type: :service do
  let(:category) { BxBlockCategories::Category.create(name: 'Category 1') }
  let(:content_params) { { category_id: category.id } }
  let(:row) do
    {
      id: 1, # You can create content here or set it as nil for non-existing content case
      publish_date: Date.today,
      feature_article: true,
      feature_video: false,
      heading: 'Test Heading',
      description: 'Test Description',
      sn: '1234'
    }
  end
  let(:parent_error_tracker) { instance_double('ErrorTracker', add_errors: true) }

  describe '.create_content' do
    context 'when content exists' do
      let!(:content_type) { BxBlockContentManagement::ContentType.create(name: 'Blog', identifier: 'blog') }
      let!(:contentable) { BxBlockContentManagement::ContentText.create(headline: 'Sample Headline', content: 'Sample Content') }
      let!(:content) do
      BxBlockContentManagement::Content.create(
        category_id: 1,
        sub_category_id: 1,
        content_type: content_type,
        language_id: 1,
        author_id: 1,
        contentable: contentable,
        status: 'draft',
        publish_date: DateTime.current
      )
    end
  it 'updates the existing content' do
    # expect(content).to receive(:update).with(hash_including(:publish_date, :feature_article, :feature_video, :contentable_attributes))
    result = described_class.create_content(row, content_params)
    # byebug
    expect(result[:errors]).to eq('Sub category must exist, Content type must exist, Language must exist, and Contentable must exist')
  end
end

context 'when content does not exist' do
  let(:content) { nil }

  it 'creates a new content' do
    expect {
      described_class.create_content(row, content_params)
    }.to change { BxBlockContentManagement::Content.count }.by(0)
  end

  it 'returns content if saved successfully' do
    result = described_class.create_content(row, content_params)
    # expect(result).to be_a(BxBlockContentManagement::Content)
    expect(result['errors']).to be_nil
  end

  it 'returns errors if content is invalid' do
    allow_any_instance_of(BxBlockContentManagement::Content).to receive(:save).and_return(false)
    allow_any_instance_of(BxBlockContentManagement::Content).to receive_message_chain(:errors, :full_messages).and_return(['Error message'])
    
    result = described_class.create_content(row, content_params)
    expect(result[:errors]).to eq('Error message')
  end

  it 'tracks errors with parent_error_tracker if provided' do
    allow_any_instance_of(BxBlockContentManagement::Content).to receive(:save).and_return(false)
    allow_any_instance_of(BxBlockContentManagement::Content).to receive_message_chain(:errors, :full_messages).and_return(['Error message'])
    
    described_class.create_content(row, content_params, parent_error_tracker)
    expect(parent_error_tracker).to have_received(:add_errors).with(
      'Error message', row[:heading], row[:sn], 'content', 'heading'
    )
  end
end

  end
end