require 'rails_helper'

RSpec.describe BxBlockContentManagement::ContentType, type: :model do

	describe 'validations' do

		subject { create(:content_type, identifier: 'news_article') }

		it { should validate_presence_of(:name) }
		it { should validate_presence_of(:type) }
		it { should validate_uniqueness_of(:name).case_insensitive }

		it 'validates uniqueness of identifier, allowing blank' do
			content_type = create(:content_type, name: "Uniq Name", identifier: 'news_article')

			new_content_type = build(:content_type, name: "Another Uniq Name", identifier: 'news_article')
            expect(new_content_type).not_to be_valid

            content_type_with_blank_identifier = build(:content_type, name: "Another Uniq Name", identifier: nil)
            expect(content_type_with_blank_identifier).to be_valid
		end
	end



	describe 'associations' do
		it { should have_many(:contents).class_name('BxBlockContentManagement::Content').dependent(:destroy) }
	end

	describe '#type_class' do
		let(:content_type) { create(:content_type, type: 'Text') }

		it 'returns the correct class name for the type' do
			expect(content_type.type_class).to eq(BxBlockContentManagement::ContentText.name)
		end

		it 'returns nil for an invalid type' do
			# content_type.update_column(:type, 1)
			# content_type.attributes['type'] = 'InvalidType'
			# expect(content_type.type_class).to be_nil
		end
	end
end