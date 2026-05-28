require 'rails_helper'

RSpec.describe BxBlockDatastorage::TeacherDocumentsController, type: :controller do
  before(:each) do
	  @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @student_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
    @school_admin_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'School Admin')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)
    @school_admin = FactoryBot.create(:account, role_id: @school_admin_role.id, school_id: @school.id)
	  @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
	  @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
    @admin_token = BuilderJsonWebToken::JsonWebToken.encode(@school_admin.id)
    @student = FactoryBot.create(:account, role_id: @student_role.id, class_division_id: @class_division.id, activated: true)
    @student_token = BuilderJsonWebToken::JsonWebToken.encode(@student.id)
    @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division])
    @subject = BxBlockCatalogue::Subject.create(subject_name: 'English')
    @ebook = FactoryBot.create(:ebook, title: 'English First Edition', subject: @subject.subject_name, author: 'John Doe', school_class_id: @school_class.class_number)
    @ebook1 = FactoryBot.create(:ebook, title: 'English Second Edition', subject: @subject.subject_name, author: 'John Doe1', school_class_id: @school_class.class_number)
    @ebook2 = FactoryBot.create(:ebook, title: 'English Third Edition', author: 'John Doe3', school_class_id: @school_class.class_number)
    @downloade_ebook1 = @teacher.student_assignments.find_or_create_by(ebook_id: @ebook1.id, ebook_download: true, downloaded_date: Date.today)
    @downloade_ebook2 = @teacher.student_assignments.find_or_create_by(ebook_id: @ebook2.id, ebook_download: true, downloaded_date: Date.today)
    @downloade_ebook = @teacher.student_assignments.find_or_create_by(ebook_id: @ebook.id, ebook_download: true, downloaded_date: Date.today, mark_as_complete_ebook: true)

    @ebook_ids = BxBlockCatalogue::StudentAssignment.where(account_id: @teacher.id, ebook_download: true).pluck(:ebook_id).uniq.sort
  end

  describe 'GET #downloaded_ebooks' do
    context 'when user is authorized' do
      it 'returns success response' do
        post :downloaded_ebooks, params: { token: @teacher_token, school_class: @school_class.class_number, subject: @subject.subject_name  }
        expect(response).to have_http_status(200)
        expect(response.body).to include('ebooks')
        expect(response.body).to include('pdf')
      end

      it 'returns success response with type completed' do
        post :downloaded_ebooks, params: { token: @teacher_token, type: 'Completed', school_class: @school_class.class_number, subject: @subject.subject_name  }
        json_res = JSON.parse(response.body)
        expect(response).to have_http_status(:success)
        expect(response.body).to include('pdf')
      end

      it 'returns success response with type pending' do
        post :downloaded_ebooks, params: { token: @teacher_token, type: 'Pending', school_class: @school_class.class_number, subject: @subject.subject_name  }
        expect(response).to have_http_status(:success)
      end
    end

    context 'when user is not authorized' do
      it 'returns unprocessable entity response' do
        post :downloaded_ebooks, params: { token: @student_token, school_class: @school_class.class_number, subject: @subject.id }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)).to include('message')
      end
    end
  end
end