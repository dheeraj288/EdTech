require 'rails_helper'

RSpec.describe BxBlockCategories::Category, type: :model do
  before(:each) do
    @category = BxBlockCategories::Category.create!(
      name: FFaker::Name.name,
      admin_user_id: 1,
      rank: 1
    )
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@category).to be_valid
    end

    it 'is not valid without a name' do
      @category.name = nil
      expect(@category).not_to be_valid
    end

    it 'is not valid without a unique identifier' do
      duplicate_category = BxBlockCategories::Category.new(identifier: @category.identifier)
      expect(duplicate_category).not_to be_valid
    end
  end

  describe 'associations' do
    it 'has and belongs to many sub_categories' do
      expect(@category.sub_categories).to be_empty
    end

    it 'has many ctas' do
      expect(@category.ctas).to be_empty
    end

    it 'has many user_categories' do
      expect(@category.user_categories).to be_empty
    end

    it 'has many accounts through user_categories' do
      expect(@category.accounts).to be_empty
    end
  end
end
