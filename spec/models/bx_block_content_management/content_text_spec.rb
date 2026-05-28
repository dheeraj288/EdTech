require 'rails_helper'

RSpec.describe BxBlockContentManagement::ContentText, type: :model do
	let(:content_text) { create(:content_text) }

	describe 'validations' do
		it { should validate_presence_of(:headline) }
		it { should validate_presence_of(:content) }
	end

	describe 'associations' do
		it { should have_many(:images).dependent(:destroy) }
		it { should have_many(:videos).dependent(:destroy).class_name('BxBlockContentManagement::Video') }
	end

	describe 'nested attributes' do
		it { should accept_nested_attributes_for(:videos).allow_destroy(true) }
		it { should accept_nested_attributes_for(:images).allow_destroy(true) }
	end

	describe '#name' do
		it 'returns the headline as the name' do
			expect(content_text.name).to eq(content_text.headline)
		end
	end

    describe '#description' do
    	it 'returns the content as the description' do
    		expect(content_text.description).to eq(content_text.content)
    	end
    end

    describe '#image_url' do
    	context 'when image are present' do
    		let!(:image) { create(:image, attached_item: content_text) }

    		it 'returns the first image url' do
    			expect(content_text.image_url).to eq(image.image_url)
    		end
    	end
    end

    describe '#video_url' do
    	context 'when videos are present' do
    		let!(:video) { create(:video, attached_item: content_text) }

    		it 'returns the first video url' do
    			expect(content_text.video_url).to eq(video.video_url)
    		end
    	end
    end
end