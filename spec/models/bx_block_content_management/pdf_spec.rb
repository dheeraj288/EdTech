require 'rails_helper'

RSpec.describe BxBlockContentManagement::Pdf, type: :model do

	describe 'associations' do
		it { should belong_to(:attached_item) }
	end

	describe 'validations' do
		it { should validate_presence_of(:pdf) }
	end

	describe 'Polymorphic Associations' do
		it 'can belong to different attached items' do
			content_text = BxBlockContentManagement::ContentText.create!(headline: 'Sample Headline', content: 'Sample Content')
			audio = BxBlockContentManagement::Audio.create!(audio: File.open('spec/fixtures/file/sample.mp3'), attached_item: content_text)
			pdf = BxBlockContentManagement::Pdf.create!(pdf: File.open('spec/fixtures/file/logo.pdf'), attached_item: audio)
			expect(pdf.attached_item).to eq(audio)
		end
	end
end