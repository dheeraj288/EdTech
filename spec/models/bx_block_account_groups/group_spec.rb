require 'rails_helper'

RSpec.describe BxBlockAccountGroups::AccountGroup, type: :model do
  # Define test data

    before(:each) do
      @role_publisher = BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
      @publisher = FactoryBot.create(:account, role_id: @role_publisher.id, full_phone_number: "8787656545", bank_account_number:"987876765654")
      @group = BxBlockAccountGroups::Group.create(name: "school")
      @account_group = BxBlockAccountGroups::AccountGroup.create!(account_id: @publisher.id, account_groups_group_id: @group.id)
    end
    
  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@account_group).to be_valid
    end

    it 'is not valid without an account' do
      @account_group.account = nil
      expect(@account_group).not_to be_valid
    end

    it 'is not valid without a group' do
      @account_group.group = nil
      expect(@account_group).not_to be_valid
    end
  end
end
