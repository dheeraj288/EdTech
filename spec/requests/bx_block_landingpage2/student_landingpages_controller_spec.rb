require 'rails_helper'

RSpec.describe BxBlockLandingpage2::StudentLandingpagesController, type: :controller do
  before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPS', phone_number: 7654321786)
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
    @subject = FactoryBot.create(:subject, subject_name: "Chemistry")
    @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division])
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
    @student_account = FactoryBot.create(:account, role_id: @role.id, school_class_id: @school_class.id, class_division_id: @class_division.id, activated: true)
    @token = BuilderJsonWebToken.encode(@student_account.id)
    @teacher_token = BuilderJsonWebToken.encode(@teacher.id)
    @ebook1 = FactoryBot.create(:ebook, title: 'Math Book', subject: @subject.subject_name, author: 'John Doe', school_class_id: '9')
    # @subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
    @subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, account_id: @teacher.id, subject_id:@subject.id )

    pdf_file = Tempfile.new(['example', '.pdf'])
	  pdf_file.write('PDF content goes here') 
	  pdf_file.rewind
	  pdf_blob = ActiveStorage::Blob.create_and_upload!(
	    io: pdf_file,
	    filename: 'example.pdf',
	    content_type: 'application/pdf'
	  )

		@assignment = BxBlockCatalogue::Assignment.new(title: "video", description: "this is PDF", subject_id:  @subject.id, subject_management: @subject_management, account_id: @teacher.id, class_division_id: @class_division.id, school_class_id: @school_class.id)

		@assignment.assignment.attach(pdf_blob)
    @assignment.thumbnail.attach(pdf_blob)
		@assignment.save
    @ebook = FactoryBot.create(:ebook)
  
  end

  describe 'GET #ebook_show_all' do
    context 'when valid parameters are provided' do
      it 'returns a list of ebooks' do
        ebook3 = FactoryBot.create(:ebook, subject: @subject.subject_name)
        ebook4 = FactoryBot.create(:ebook, subject: @subject.subject_name)
        ebook5 = FactoryBot.create(:ebook, subject: 'Chemistry')
    
        BxBlockBulkUploading::RemoveBook.create(account_id: @student_account.id, ebook_id: ebook3.id)

        get :ebook_show_all, params: { token: @token, subject: 'Java', search_term: ebook3.title }

        expect(response).to have_http_status(:not_found)
      end
    end

    it 'returns a list of according search ebooks' do
      class_id = @student_account.class_division.school_class.class_number
      books = create_list(:ebook, 5, subject: @subject.subject_name, school_class_id: class_id)

      get :ebook_show_all, params: { token: @token }

      expect(response).to have_http_status(:ok)
    end

    it 'No matching books found' do
      ebook3 = FactoryBot.create(:ebook, subject: @subject.subject_name)
     
      BxBlockBulkUploading::RemoveBook.create(account_id: @student_account.id, ebook_id: ebook3.id)

      get :ebook_show_all, params: { token: @token, subject: 'Java' }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST #hide_ebook' do
    context 'when valid parameters and PIN are provided' do
      it 'hides the ebook successfully without previously downloaded parameters' do
        ebook = FactoryBot.create(:ebook, subject: @subject.subject_name)
        @student_account.update(pin: '1234', activated: true)
       
        post :hide_ebook, params: { token: @token, ebook_id: ebook.id, pin: '1234' }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['success']).to eq('Ebook delete successfully.')
      end

      it 'hides the ebook successfully with previously downloaded parameters' do
          ebook1 = FactoryBot.create(:ebook, subject: @subject.subject_name)
          @student_account.update(pin: '1234', activated: true)

          post :hide_ebook, params: { token: @token, ebook_id: ebook1.id, pin: '1234', previously_downloaded: true }
          expect(response).to have_http_status(:ok)
          expect(JSON.parse(response.body)['success']).to eq('Ebook delete successfully.')
      end

      context 'when valid parameters and PIN are provided' do
        it 'hides the ebook successfully' do
          ebook = FactoryBot.create(:ebook, subject: @subject.subject_name)

          @student_account.update(pin: '1234', activated: true)
          post :hide_ebook, params: { token: @token, ebook_id: ebook.id, pin: '12345' }

          expect(response).to have_http_status(:unprocessable_entity)
        end
      end
    end
  end

  describe 'GET #assigned_assignment_index' do
    before(:each) do
      @student_account.student_assignments.find_or_create_by(assignment_id: @assignment.id, assignment_download: true)
    end
    it 'returns a list of assignments for the given student' do
      get :assigned_assignment_index, params: { token: @token }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("thumbnail")

    end

    it 'returns a list of assignments when type completed' do
      @student_account.student_assignments.update(assignment_id: @assignment.id, mark_as_complete: true)
      get :assigned_assignment_index, params: {type: "completed", token: @token }
      expect(response).to have_http_status(:ok)
    end

    it 'returns a list of assignments when type pending' do
      get :assigned_assignment_index, params: { type: "pending", token: @token }
      expect(response).to have_http_status(:ok)
    end

    it 'returns a list of assignments for the given student with subject filter' do

      get :assigned_assignment_index, params: {token: @token, subject: @subject.subject_name }

      expect(response).to have_http_status(:ok)
    end
  end

  describe 'POST #mark_as_complete_assignment' do
    it 'changes the student assignment' do
      post :mark_as_complete_assignment, params: { token: @token, assignments_id: @assignment.id, account_id: @student_account.id }
      expect(response).to have_http_status(:ok)
    end
    it 'changes the student assignment not found' do
      post :mark_as_complete_assignment, params: { token: @token, assignments_id: @assignment.id+99, account_id: @student_account.id }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST #mark_ebook_completed' do
    it 'changes the student ebook' do
      post :mark_ebook_completed, params: { token: @token, ebook_id: @ebook.id, account_id: @student_account.id }
      expect(response).to have_http_status(:ok)
    end
    it 'changes the student ebook not found' do
      post :mark_ebook_completed, params: { token: @token, ebook_id: @ebook.id+95, account_id: @student_account.id }
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST #assignment_ebook_download' do
    it 'when download assignment ' do
      post :assignment_ebook_download, params: { token: @token, assignment_id: @assignment.id, account_id: @student_account.id }
      expect(response).to have_http_status(:ok)
    end
    it 'when download ebook by teacher ' do
      post :assignment_ebook_download, params: { token: @teacher_token, ebook_id: @ebook.id, account_id: @teacher.id }
      expect(response).to have_http_status(:ok)
    end

    it 'when data not available ' do
      post :assignment_ebook_download, params: { token: @teacher_token, account_id: @teacher.id }
      expect(response).to have_http_status(:not_found)
    end
  end
end
