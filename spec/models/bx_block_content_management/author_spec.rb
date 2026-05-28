require 'rails_helper'

RSpec.describe BxBlockContentManagement::Author, type: :model do
	describe 'validations' do

		it 'should validate presence of name' do
			author = BxBlockContentManagement::Author.new
			expect(author).not_to be_valid
		end

		it 'should validate length of bio' do
			author = BxBlockContentManagement::Author.new(name: 'Author Name', bio: 'x' * 501)
			expect(author).not_to be_valid
		end
	end

	describe 'associations' do

		it { is_expected.to have_many(:contents).class_name('BxBlockContentManagement::Content').dependent(:destroy) }
		it { is_expected.to have_one(:image).dependent(:destroy) }
	end

	describe 'nested attributes' do
		it { should accept_nested_attributes_for(:image).allow_destroy(true) }
	end
end