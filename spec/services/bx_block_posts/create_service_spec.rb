require 'rails_helper'
RSpec.describe BxBlockPosts::Create, type: :service do
 before(:each) do
     @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
     @school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
     @account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
     @category = BxBlockCategories::Category.create(name: FFaker::Name.name)
     @sub_category = BxBlockCategories::SubCategory.create(name: FFaker::Name.name, parent_id: 1)
     @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
     @post =FactoryBot.create(:post, account: @account, category: @category, sub_category: @sub_category) 
  end
  
  let(:valid_post_attributes) { { body: 'Test Post' } }
  let(:invalid_post_attributes) { { body: '' } }

  describe '#execute' do
    context 'when post attributes are invalid' do
      it 'does not create a post and returns an unsaved post' do
        service = BxBlockPosts::Create.new(@account, invalid_post_attributes)
        new_post = service.execute
        expect(new_post.errors[:body]).to include("can't be blank")
      end
    end
  end
end
