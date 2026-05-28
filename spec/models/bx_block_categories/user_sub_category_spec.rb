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
    @sub_category = BxBlockCategories::SubCategory.create!(
      name: FFaker::Name.name,
      categories: [@category]
    )
    @user_sub_category = BxBlockCategories::UserCategory.create!(
      account_id: @account.id,
      category_id: @category.id
    )
  end

  describe 'associations' do
    it "belongs to account" do
      expect(@user_sub_category.account).to eq(@account)
    end

    it "belongs to sub_category" do
      expect(@user_sub_category.category).to eq(@category)
    end
  end
end
