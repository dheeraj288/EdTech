require 'rails_helper'

RSpec.describe BxBlockAnnotations::Annotation, type: :model do
  before(:each) do
    @role_publisher = BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
    @account = FactoryBot.create(:account, role_id: @role_publisher.id, full_phone_number: "8787656545", bank_account_number:"987876765654")
    @annotation = BxBlockAnnotations::Annotation.create!(account: @account)
  end
  
  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@annotation).to be_valid
    end

    it 'is not valid without an account' do
      @annotation.account = nil
      expect(@annotation).not_to be_valid
    end
  end
end
