require 'rails_helper'

RSpec.describe BxBlockDocumentstorage2::SchoolAdminBookStoresController, type: :controller do
  before(:each) do
	  @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @student_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
    @school_admin_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'School Admin')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)
    @school_admin = FactoryBot.create(:account, role_id: @school_admin_role.id, school_id: @school.id)
	  @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
	  @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
	  @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division])
    @admin_token = BuilderJsonWebToken::JsonWebToken.encode(@school_admin.id)
    @subject = FactoryBot.create(:subject, subject_name: "Physics")
    @student = FactoryBot.create(:account, role_id: @student_role.id, class_division_id: @class_division.id, activated: true)
    @student_token = BuilderJsonWebToken::JsonWebToken.encode(@student.id)
    @ebook = FactoryBot.create(:ebook, title: 'Math First Edition', subject: @subject.subject_name, author: 'John Doe', school_class_id: '3')
  end

  let(:request_params) do
    {
      token: @admin_token, school_class: @school_class.class_number, division: @class_division.division_name, type: 'Student', ebook_id: @ebook.id
    }
  end

  describe 'GET #student_details_ebooks' do
    context 'when user is authorized' do
      it 'returns success response' do
        post :student_details_ebooks, params: request_params
        expect(response).to have_http_status(:success)
      end

      it 'renders the students JSON response' do
        post :student_details_ebooks, params: request_params
        expect(response).to have_http_status(:success)
      end

      it 'renders the teachers JSON response' do
        post :student_details_ebooks, params: { token: @admin_token, school_class: @school_class.class_number, division: @class_division.division_name, ebook_id: @ebook.id, type: 'Teacher' }
        expect(response).to have_http_status(:success)
      end

      it 'renders the combined JSON response' do
        post :student_details_ebooks, params: { token: @admin_token, school_class: @school_class.class_number, division: @class_division.division_name, ebook_id: @ebook.id }
        expect(response).to have_http_status(:success)
      end
    end

    context 'when user is not authorized' do
      it 'returns unprocessable entity response' do
        post :student_details_ebooks, params: { token: @student_token, school_class: @school_class.class_number, division: @class_division.division_name, type: 'Student', ebook_id: @ebook.id }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to include('message')
      end
    end
  end
end