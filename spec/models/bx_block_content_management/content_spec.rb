require 'rails_helper'

RSpec.describe BxBlockContentManagement::Content, type: :model do

	let!(:category) { BxBlockCategories::Category.create(name: 'Sample Category') }
    let!(:sub_category) { BxBlockCategories::SubCategory.create(name: 'Sample SubCategory') }
    let!(:content_type) { BxBlockContentManagement::ContentType.create(name: 'Blog', identifier: 'blog') }
    let!(:language) { BxBlockLanguageOptions::Language.create(name: 'English') }
    let!(:author) { BxBlockContentManagement::Author.create(name: 'Author Name') }
    let!(:contentable) { BxBlockContentManagement::ContentText.create(headline: 'Sample Headline', content: 'Sample Content') }

    let!(:content) do
    	BxBlockContentManagement::Content.create(
    		category: category,
    		sub_category: sub_category,
    		content_type: content_type,
    		language: language,
    		author: author,
    		contentable: contentable,
    		status: 'draft',
    		publish_date: DateTime.current
    	)
    end

    describe 'associations' do
		it { should belong_to(:category).class_name('BxBlockCategories::Category') }
		it { should belong_to(:sub_category).class_name('BxBlockCategories::SubCategory') }
		it { should  belong_to(:content_type).class_name('BxBlockContentManagement::ContentType') }
		it { should  belong_to(:language).class_name('BxBlockLanguageOptions::Language') }
		it { should  belong_to(:author).class_name('BxBlockContentManagement::Author').optional }
		it { should have_many(:bookmarks).class_name('BxBlockContentManagement::Bookmark').dependent(:destroy) }
		it { should have_many(:account_bookmarks).class_name('AccountBlock::Account').through(:bookmarks) }
	end

	describe 'Polymorphic association' do
		it 'checks if contentable is Polymorphic' do
			expect(BxBlockContentManagement::Content.reflect_on_association(:contentable).options[:polymorphic]).to be true

		end
	end

	describe 'validations' do
		context 'when content_type is blog' do
			it 'validates presence of author' do
				content.content_type = content_type
				content.author = nil
				expect(content.valid?).to be_falsy
			end
		end

		context 'when status is publish' do
			it 'validates presence of publish_date' do
				content.status = 'publish'
				content.publish_date = nil
				expect(content.valid?).to be_falsy
			end
		end

		context 'when feedback is required on rejection' do
			it 'validates presence of feedback when content is rejected' do
				content.review_status = 'rejected'
				content.feedback = nil
				expect(content.valid?).to be_falsy
			end
		end

		it 'validates max tag character length' do
			content.tag_list.add('a' * 36)
			expect(content.valid?).to be_falsy
			expect(content.errors[:tag]).to include("#{content.tag_list.first} must be shorter than #{BxBlockContentManagement::Content::MAX_TAG_CHARACTERS} characters maximum")
		end
	end

	# describe 'scopes' do
	# 	it 'returns published content' do
	# 		published_content = BxBlockContentManagement::Content.create(category: category, sub_category: sub_category, content_type: content_type, language: language, author: author, contentable: contentable, status: 'publish', publish_date: DateTime.current - 1.day)
	# 		expect(BxBlockContentManagement::Content.published).to include(published_content)
	# 	end

	# 	it 'returns blog content' do
	# 		blog_content = BxBlockContentManagement::Content.create(category: category, sub_category: sub_category, content_type: content_type, language: language, author: author, contentable: contentable, status: 'draft')
	# 		expect(BxBlockContentManagement::Content.blog_content).to include(blog_content)
	# 	end

	# 	it 'returns non archived content' do
	# 		non_archived_content = BxBlockContentManagement::Content.create(category: category, sub_category: sub_category, content_type: content_type, language: language, author: author, contentable: contentable, status: 'draft', archived: false)
	# 		expect(BxBlockContentManagement::Content.non_archived).to include(non_archived_content)
	# 	end

	# 	it 'returns archived content' do
	# 		archived_content = BxBlockContentManagement::Content.create(category: category, sub_category: sub_category, content_type: content_type, language: language, author: author, contentable: contentable, status: 'draft', archived: true)
	# 		expect(BxBlockContentManagement::Content.archived).to include(archived_content)
	# 	end
	# end
    
    describe '#contentable_attributes=' do
    	it 'sets the correct contatable_type based on content_type' do
    		content.contentable_attributes = { headline: 'Updated Headline', content: 'Updated Content'}
    		expect(content.contentable).to be_falsy
    	end
    end

    describe 'custom methods' do
    	it 'returns contentable name' do
    		expect(content.name).to eq(content.contentable.name)
    	end

    	it 'returns contentable description' do
    		expect(content.description).to eq(content.contentable.description)
    	end

    	it 'returns contentable image url' do
    		expect(content.image).to eq(content.contentable.image_url)
    	end

    	it 'returns contentable video url' do
    		expect(content.video).to eq(content.contentable.video_url)
    	end

    	it 'returns contentable audio url' do
    		expect(content.audio).to eq(content.contentable.audio_url)
    	end

    	it 'returns contentable study material url' do
    		expect(content.study_material).to eq(content.contentable.study_material_url)
    	end
    end

end
