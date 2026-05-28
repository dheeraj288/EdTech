require 'rails_helper'

RSpec.describe BxBlockPosts::Update, type: :service do
  before(:each) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    @account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
    @category = BxBlockCategories::Category.create(name: FFaker::Name.name)
    @sub_category = BxBlockCategories::SubCategory.create(name: FFaker::Name.name, parent_id: 1)
    @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
    @post =FactoryBot.create(:post, account: @account, category: @category, sub_category: @sub_category) 
  end
  
  let(:valid_update_attributes) { { body: 'Updated Post' } }
  let(:invalid_update_attributes) { { body: '' } }

  describe '#execute' do
    context 'when post attributes are valid' do
      it 'updates and returns the post' do
        service = BxBlockPosts::Update.new(@post, valid_update_attributes)
        updated_post = service.execute
        expect(updated_post.body).to eq('Updated Post')
        expect(updated_post.account).to eq(@account)
        expect(updated_post.category_id).to eq(@category.id)
        expect(updated_post.sub_category_id).to eq(@sub_category.id)
      end
    end

    context 'when post attributes are invalid' do
      it 'does not update the post and returns an unsaved post' do
        service = BxBlockPosts::Update.new(@post, invalid_update_attributes)
        updated_post = service.execute
        expect(updated_post.errors[:body]).to include("can't be blank")
      end
    end
  end
end
