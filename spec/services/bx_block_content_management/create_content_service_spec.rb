require 'rails_helper'

RSpec.describe BxBlockContentManagement::CreateContentService do
  let(:sheet_content) { { searchable_text: "Sample Content", status: "published" } }
  let(:sub_category) { double(id: 1) }
  let(:language) { double(id: 1) }
  let(:category) { double(id: 1) }
  let(:tags) { ["tag1", "tag2"] }
  let(:content_type) { double(identifier: "identifier", id: 1) }
  let(:parent_error_tracker) { double }

  describe '.create_content' do
    context 'when content type is Text' do
      before do
        allow(content_type).to receive(:type).and_return("Text")
        allow(BxBlockContentManagement::TextService).to receive(:create_content)
      end
  it 'calls create_content on TextService' do
    expect(BxBlockContentManagement::TextService).to receive(:create_content).with(
      sheet_content,
      {
        category_id: category.id,
        sub_category_id: sub_category.id,
        language_id: language.id,
        searchable_text: sheet_content[:searchable_text],
        content_type_id: content_type.id,
        status: sheet_content[:status],
        tag_list: tags
      },
      content_type.identifier,
      parent_error_tracker
    )

    described_class.create_content(content_type, sheet_content, sub_category, language, category, tags, parent_error_tracker)
  end
end

context 'when content type is Videos' do
  before do
    allow(content_type).to receive(:type).and_return("Videos")
    allow(BxBlockContentManagement::VideoService).to receive(:create_content)
  end

  it 'calls create_content on VideoService' do
    expect(BxBlockContentManagement::VideoService).to receive(:create_content).with(
      sheet_content,
      {
        category_id: category.id,
        sub_category_id: sub_category.id,
        language_id: language.id,
        searchable_text: sheet_content[:searchable_text],
        content_type_id: content_type.id,
        status: sheet_content[:status],
        tag_list: tags
      },
      parent_error_tracker
    )

    described_class.create_content(content_type, sheet_content, sub_category, language, category, tags, parent_error_tracker)
  end
end

context 'when content type is Live Stream' do
  before do
    allow(content_type).to receive(:type).and_return("Live Stream")
    allow(BxBlockContentManagement::LiveStreamService).to receive(:create_content)
  end

  it 'calls create_content on LiveStreamService' do
    expect(BxBlockContentManagement::LiveStreamService).to receive(:create_content).with(
      sheet_content,
      {
        category_id: category.id,
        sub_category_id: sub_category.id,
        language_id: language.id,
        searchable_text: sheet_content[:searchable_text],
        content_type_id: content_type.id,
        status: sheet_content[:status],
        tag_list: tags
      },
      parent_error_tracker
    )

    described_class.create_content(content_type, sheet_content, sub_category, language, category, tags, parent_error_tracker)
  end
end

context 'when content type is AudioPodcast' do
  before do
    allow(content_type).to receive(:type).and_return("AudioPodcast")
    allow(BxBlockContentManagement::AudioPodcastService).to receive(:create_content)
  end

  it 'calls create_content on AudioPodcastService' do
    expect(BxBlockContentManagement::AudioPodcastService).to receive(:create_content).with(
      sheet_content,
      {
        category_id: category.id,
        sub_category_id: sub_category.id,
        language_id: language.id,
        searchable_text: sheet_content[:searchable_text],
        content_type_id: content_type.id,
        status: sheet_content[:status],
        tag_list: tags
      },
      parent_error_tracker
    )

    described_class.create_content(content_type, sheet_content, sub_category, language, category, tags, parent_error_tracker)
  end
end

context 'when content type is Test' do
  before do
    allow(content_type).to receive(:type).and_return("Test")
    allow(BxBlockContentManagement::TestService).to receive(:create_content)
  end

  it 'calls create_content on TestService' do
    expect(BxBlockContentManagement::TestService).to receive(:create_content).with(
      sheet_content,
      {
        category_id: category.id,
        sub_category_id: sub_category.id,
        language_id: language.id,
        searchable_text: sheet_content[:searchable_text],
        content_type_id: content_type.id,
        status: sheet_content[:status],
        tag_list: tags
      },
      parent_error_tracker
    )

    described_class.create_content(content_type, sheet_content, sub_category, language, category, tags, parent_error_tracker)
  end
end

context 'when content type is Epub' do
  before do
    allow(content_type).to receive(:type).and_return("Epub")
    allow(BxBlockContentManagement::EpubService).to receive(:create_content)
  end

  it 'calls create_content on EpubService' do
    expect(BxBlockContentManagement::EpubService).to receive(:create_content).with(
      sheet_content,
      {
        category_id: category.id,
        sub_category_id: sub_category.id,
        language_id: language.id,
        searchable_text: sheet_content[:searchable_text],
        content_type_id: content_type.id,
        status: sheet_content[:status],
        tag_list: tags
      },
      parent_error_tracker
    )

    described_class.create_content(content_type, sheet_content, sub_category, language, category, tags, parent_error_tracker)
  end
end

context 'when content type is unknown' do
  before do
    allow(content_type).to receive(:type).and_return("UnknownType")
  end

  it 'does not call any service' do
    expect(BxBlockContentManagement::TextService).not_to receive(:create_content)
    expect(BxBlockContentManagement::VideoService).not_to receive(:create_content)
    expect(BxBlockContentManagement::LiveStreamService).not_to receive(:create_content)
    expect(BxBlockContentManagement::AudioPodcastService).not_to receive(:create_content)
    expect(BxBlockContentManagement::TestService).not_to receive(:create_content)
    expect(BxBlockContentManagement::EpubService).not_to receive(:create_content)

    described_class.create_content(content_type, sheet_content, sub_category, language, category, tags, parent_error_tracker)
  end
end

  end
end