require 'rails_helper'

RSpec.describe BxBlockCategories::UserCategory, type: :model do
  before(:each) do
    @role_publisher = BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
    @account = FactoryBot.create(:account, role_id: @role_publisher.id, full_phone_number: "8787656545", bank_account_number: FFaker::Number.number(digits: 14))
    @category = BxBlockCategories::Category.create!(
      name: FFaker::Name.name,
      admin_user_id: 1,
      rank: 1
    )
    @user_category = BxBlockCategories::UserCategory.create!(
      account: @account,
      category: @category
    )
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@user_category).to be_valid
    end

    it 'is not valid without an account' do
      @user_category.account = nil
      expect(@user_category).not_to be_valid
    end

    it 'is not valid without a category' do
      @user_category.category = nil
      expect(@user_category).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to an account' do
      expect(@user_category.account).to eq(@account)
    end

    it 'belongs to a category' do
      expect(@user_category.category).to eq(@category)
    end
  end
end
