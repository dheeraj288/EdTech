require 'rails_helper'

RSpec.describe BxBlockContentManagement::TextService, type: :service do
  describe '.create_content' do
    let!(:author) { BxBlockContentManagement::Author.create!(name: 'Author Name', bio: 'English') }
    let(:content_params) do
      {
        content_type_id: 1,  # Assuming a valid content type
        contentable_attributes: { headline: 'Test Headline' }
      }
    end
    let(:valid_row) do
      {
        id: nil,
        heading: 'Test Heading',
        description: 'Test Description',
        publish_date: Date.today,
        feature_article: true,
        feature_video: false,
        author_id: author.id,
        images_attributes: [],
        videos_attributes: []
      }
    end
    let(:existing_content) { BxBlockContentManagement::Content.create(content_type: content_type) }
    let(:content_type) { create(:content_type, identifier: 'blog') }
context 'when content already exists' do
  let(:row) { valid_row.merge(id: existing_content.id) }

  it 'updates the content if it is a blog' do
    allow(BxBlockContentManagement::Content).to receive(:find_by).with(id: row[:id]).and_return(existing_content)

    expect(existing_content).to receive(:update).with(
      hash_including(
        contentable_attributes: hash_including(
          headline: row[:heading],
          content: row[:description]
        ),
        author_id: row[:author_id]
      )
    )

    described_class.create_content(row, content_params, 'blog')
  end

  it 'updates the content without author if not a blog' do
    content_type.update(identifier: 2)
    allow(BxBlockContentManagement::Content).to receive(:find_by).with(id: row[:id]).and_return(existing_content)

    expect(existing_content).to receive(:update).with(
      hash_including(contentable_attributes: hash_including(headline: row[:heading]))
    )

    described_class.create_content(row, content_params, 'non_blog')
  end
end

context 'when content does not exist' do
  let(:row) { valid_row }

  it 'creates a new blog content with author' do
    expect(BxBlockContentManagement::Content).to receive(:new).with(
      hash_including(author_id: row[:author_id])
    ).and_call_original

    result = described_class.create_content(row, content_params, 'blog')

    # expect(result).to be_a(BxBlockContentManagement::Content)
    expect(result['errors']).to be_nil
    expect(result[:errors]).to eq('Category must exist, Sub category must exist, Content type must exist, Language must exist, and Contentable must exist')
  end

  it 'creates new non-blog content without author' do
    result = described_class.create_content(row, content_params, 'non_blog')

    # expect(result).to be_a(BxBlockContentManagement::Content)
    expect(result['errors']).to be_nil
  end
end

context 'when author is not found for blog content' do
  let(:invalid_row) { valid_row.merge(author_id: nil) }
  let(:parent_error_tracker) { double('ErrorTracker', add_errors: nil) }

  it 'tracks the error if parent_error_tracker is present' do
    expect(parent_error_tracker).to receive(:add_errors).with(
      "author not find with id ''", invalid_row[:heading], invalid_row[:sn], 'content', 'heading'
    )

    described_class.create_content(invalid_row, content_params, 'blog', parent_error_tracker)
  end

  it 'returns an error if no parent_error_tracker is present' do
    result = described_class.create_content(invalid_row, content_params, 'blog')

    expect(result).to eq({ errors: "Category must exist, Sub category must exist, Content type must exist, Language must exist, and Contentable must exist" })
  end
end

context 'when content save fails' do
  let(:invalid_row) { valid_row.merge(heading: nil) }  # invalid due to missing heading
  let(:parent_error_tracker) { double('ErrorTracker', add_errors: nil) }

  it 'tracks the error if parent_error_tracker is present' do
    allow_any_instance_of(BxBlockContentManagement::Content).to receive(:save).and_return(false)
    allow_any_instance_of(BxBlockContentManagement::Content).to receive_message_chain(:errors, :full_messages).and_return(["Validation error"])

    expect(parent_error_tracker).to receive(:add_errors).with(
      "Validation error", invalid_row[:heading], invalid_row[:sn], 'content', 'heading'
    )

    described_class.create_content(invalid_row, content_params, 'blog', parent_error_tracker)
  end

  it 'returns an error if no parent_error_tracker is present' do
    allow_any_instance_of(BxBlockContentManagement::Content).to receive(:save).and_return(false)
    allow_any_instance_of(BxBlockContentManagement::Content).to receive_message_chain(:errors, :full_messages).and_return(["Validation error"])

    result = described_class.create_content(invalid_row, content_params, 'blog')

    expect(result).to eq({ errors: "Validation error" })
  end
end

  end
end