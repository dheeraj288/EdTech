require 'rails_helper'

RSpec.describe BxBlockPosts::Post, type: :model do
	let(:category) { BxBlockCategories::Category.create(name: 'Test Category') }
	let(:sub_category) { BxBlockCategories::SubCategory.create(name: 'Test SubCategory') }
	subject {
		BxBlockPosts::Post.new(
			category: category,
			sub_category: sub_category,
			account_id: 1,
			body: 'This is test post.'
		)
	}

	context 'validations' do
		it 'validates presence of body' do
			subject.body = nil
			expect(subject).not_to be_valid

		end
	end
end