require 'rails_helper'

RSpec.describe BxBlockAnnotations::Annotation, type: :model do
  before(:each) do
    @role_publisher = BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
    @account = FactoryBot.create(:account, role_id: @role_publisher.id, full_phone_number: "8787656545")
    @address = BxBlockAddress::Address.create!(addressble_id: @account.id,address_type: "Home")
  end
  
  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(@address).to be_valid
    end

    it 'is not valid without an account' do
      @address.address_type = nil
      expect(@address).not_to be_valid
    end
  end
end