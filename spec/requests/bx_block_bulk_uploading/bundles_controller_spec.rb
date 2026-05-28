require 'rails_helper'

RSpec.describe BxBlockBulkUploading::BundlesController, type: :controller do
  before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPS', phone_number: 8765432178)
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @student_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
    @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division])
    @student = FactoryBot.create(:account, role_id: @student_role.id, class_division_id: @class_division.id, activated: true)
    @student_token = BuilderJsonWebToken::JsonWebToken.encode(@student.id)
    @ebook1 = FactoryBot.create(:ebook)
    @bundle = FactoryBot.create(:bundle_management, ebooks: [@ebook1])
  end

  describe '#show' do
    it 'checks response status and response object' do
      get :show, params: {id: @bundle.id, token: @student_token }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("data")
      expect(response.body).to include("id")
      expect(response.body).to include("ebooks")
      expect(response.body).to include("ebook_purchased_status")
      expect(response.body).to include("price")
      expect(response.body).to include("total")
      expect(response.body).to include("tax_value")
      expect(response.body).to include("item_count")
      expect(response.body).to include("total_item")
      expect(response.body).to include("tax_amount")
      expect(response.body).to include("class")
      expect(response.body).to include("image_url")
      expect(response.body).to include("assigned")
    end

  end
end