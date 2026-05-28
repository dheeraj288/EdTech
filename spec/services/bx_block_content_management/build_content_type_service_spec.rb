require 'rails_helper'

RSpec.describe BxBlockContentManagement::BuildContentType do
  describe '.call' do
    let(:content_types_array) do
      [
        {name: "News Articles", type: "Text", identifier: "news_article"},
        {name: "Blogs", type: "Text", identifier: "blog"},
        {name: "Videos (short)", type: "Videos", identifier: "video_short"},
        {name: "Videos (full length)", type: "Videos", identifier: "video_full"},
        {name: "Live Streaming", type: "Live Stream", identifier: "live_streaming"},
        {name: "Audio Podcast", type: "AudioPodcast", identifier: "audio_podcast"},
        {name: "Quiz (No analytics)", type: "Test", identifier: "quiz"},
        {name: "Assessment (with analytics)", type: "Test", identifier: "assessment"},
        {name: "Study Materials (PDFs/ PPTs/ Word)", type: "Epub", identifier: "study_material"}
      ]
    end
before do
  allow(described_class).to receive(:content_types_array).and_return(content_types_array)
end

it 'creates content types if they do not exist' do
  content_types_array.each do |content_type|
    where_chain = double('ActiveRecord::Relation')

    expect(BxBlockContentManagement::ContentType).to receive(:where)
      .with('lower(name) = ?', content_type[:name].downcase)
      .and_return(where_chain)

    expect(BxBlockContentManagement::ContentType).to receive(:where)
      .with(identifier: content_type[:identifier])
      .and_return(where_chain)

    expect(where_chain).to receive(:or)
      .with(where_chain).and_return(where_chain)

    expect(where_chain).to receive(:first_or_create)
      .with(content_type)
  end

  described_class.call
end

it 'does not create duplicate content types if they already exist' do
  content_types_array.each do |content_type|
    where_chain = double('ActiveRecord::Relation')
    identifier_where_chain = double('ActiveRecord::Relation')

    expect(BxBlockContentManagement::ContentType).to receive(:where)
      .with('lower(name) = ?', content_type[:name].downcase)
      .and_return(where_chain)

    
    expect(BxBlockContentManagement::ContentType).to receive(:where)
      .with(identifier: content_type[:identifier])
      .and_return(identifier_where_chain)

    expect(where_chain).to receive(:or)
     .with(identifier_where_chain)
     .and_return(where_chain)  

    existing_content_type = double('BxBlockContentManagement::ContentType') 
    expect(where_chain).to receive(:first_or_create)
      .with(content_type)
      .and_return(existing_content_type)
  end

  described_class.call
end

  end
end