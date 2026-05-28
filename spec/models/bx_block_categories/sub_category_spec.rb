require 'rails_helper'

RSpec.describe BxBlockCategories::SubCategory, type: :model do
  before(:each) do
    @category = BxBlockCategories::Category.create!(
      name: FFaker::Name.name,
      admin_user_id: 1,
      rank: 1
    )
    @sub_category = BxBlockCategories::SubCategory.create!(
      name: FFaker::Name.name,
      categories: [@category]
    )
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@sub_category).to be_valid
    end

    it 'is not valid without a name' do
      @sub_category.name = nil
      expect(@sub_category).not_to be_valid
    end

    it 'is not valid without a unique name' do
      duplicate_sub_category = BxBlockCategories::SubCategory.new(name: @sub_category.name)
      expect(duplicate_sub_category).not_to be_valid
    end

    it 'is not valid without categories or a parent' do
      @sub_category.categories = []
      @sub_category.parent = nil
      expect(@sub_category).not_to be_valid
    end
  end

  describe 'associations' do
    it 'has and belongs to many categories' do
      expect(@sub_category.categories).to include(@category)
    end

    it 'has many sub_categories' do
      child_sub_category = BxBlockCategories::SubCategory.create!(
        name: FFaker::Name.name,
        parent: @sub_category
      )
      expect(@sub_category.sub_categories).to include(child_sub_category)
    end

    it 'has many user_sub_categories' do
      expect(@sub_category.user_sub_categories).to be_empty
    end

    it 'has many accounts through user_sub_categories' do
      expect(@sub_category.accounts).to be_empty
    end
  end
end
