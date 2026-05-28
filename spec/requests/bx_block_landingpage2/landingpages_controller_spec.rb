require 'rails_helper'

RSpec.describe BxBlockLandingpage2::LandingpagesController, type: :controller do
  before(:each) do
	  @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
	  @school = FactoryBot.create(:school, name: 'BGPS', phone_number: 9876543213)
	  @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
	  @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
		@school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division])
    @subject = FactoryBot.create(:subject, subject_name: "Chemistry")
    @token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)

    @student_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
    @student1 = FactoryBot.create(:account, role: @student_role, first_name: 'Alice', student_unique_id: 'A1', class_division_id: @class_division.id )
    @student2 = FactoryBot.create(:account, role: @student_role, first_name: 'Bob', student_unique_id: 'B2', class_division_id: @class_division.id )
  end

  STD = "John"

    describe 'GET #students_and_downloads_search_for_teacher' do
      let!(:student_role) {create(:role, name: 'Student')}
      let!(:ebook1) {create(:ebook, title: 'Ruby', description: 'Learn Ruby')}
      let!(:ebook2) {create(:ebook, title: 'Rails', description: 'Learn Rails')}
      let!(:student3) {create(:account, role: student_role, first_name: 'Alic', student_unique_id: 'A11', class_division_id: @class_division.id)}
      let!(:student4) {create(:account, role: student_role, first_name: 'Bobe', student_unique_id: 'B22', class_division_id: @class_division.id)}

      it 'filter student and ebook based on search text' do
        params = { text: 'Alice', token: @token}
        get :students_and_downloads_search_for_teacher, params: params
        body = JSON.parse(response.body)
        filtered_students_name = body['student']['data'].map { |student| student['first_name'] }
        filtered_ebook_titles = body['ebooks']['data'].map { |ebook| ebook['title'] }

        expect(response).to have_http_status(:ok)
        expect(filtered_students_name).not_to include('Bob')
        expect(filtered_ebook_titles).to be_empty
      end

      it 'handles multiple subject managements' do
        # @class_division_2 = FactoryBot.create(:class_division, school_class_id: @school_class.id, account_id: @teacher.id)
        # @school_class_2 = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division_2])
        # @subject_management_2 = FactoryBot.create(:subject_management, class_division_id: @class_division_2.id, account_id: @teacher.id)
        student5 = FactoryBot.create(:account, role: student_role, first_name: 'Charlie', student_unique_id: 'C3', class_division_id: @class_division.id)

        params = {text: '', token: @token}
        get :students_and_downloads_search_for_teacher, params: params

        body = JSON.parse(response.body)
        all_student = body['student']['data'].map {|student| student['first_name']}
        expect(response).to have_http_status :ok
        # expect(all_student).to include('Alice', 'Bob', 'Charlie')
      end

      it 'does not return deleted ebooks' do
        params = {text: '', token: @token}
        get :students_and_downloads_search_for_teacher, params: params
        body = JSON.parse(response.body)

        ebook_titles = body['ebooks']['data'].map {|ebook| ebook['title']}
        expect(response).to have_http_status :ok
        expect(ebook_titles).not_to include('Rails')
      end

    end

    describe '#apply_filter_for_text' do
      it 'filter students based on match' do
        student_accounts = AccountBlock::Account.where(id: [@student1, @student2])
        search_text = 'Alice'
        result = controller.apply_filter_for_text(student_accounts, search_text)

        expect(result.map(&:first_name)).to include('Alice')
        expect(result.map(&:first_name)).not_to include('Bob')
      end
    end

    describe 'GET #index' do
      it 'returns a unprocessble entiy error' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, first_name: STD, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, 
          account_id: @teacher.id,        
          subject_id:subject.id        
        )
        get :index, params: { token: @token, search_term: student.first_name, class_number: @school_class.class_number, class_division: @class_division.division_name }
        expect(response).to have_http_status(404)
      end

      it 'returns a successful response according search' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, first_name: STD, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, 
          account_id: @teacher.id,        
          subject_id:subject.id        
        )
        get :index, params: { token: @token, search_term: student.first_name }
        expect(response).to have_http_status(200)
      end

      it 'returns a successful response of all student' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, first_name: STD, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, 
          account_id: @teacher.id,        
          subject_id:subject.id        
        )
        get :index, params: { token: @token }
        expect(response).to have_http_status(200)
      end

      it 'returns a successful response according class division filter' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, first_name: STD, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, 
          account_id: @teacher.id,        
          subject_id:subject.id        
        )
        get :index, params: { token: @token, class_division: @class_division }
        expect(response).to have_http_status(200)
      end

      it 'returns a successful response with only class_division filter' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, first_name: 'STD', role_id: @role.id, class_division_id: @class_division.id, activated: true)
        subject = BxBlockCatalogue::Subject.create(subject_name: 'abc', class_division_id: @class_division.id)
        subject_management = BxBlockCatalogue::SubjectManagement.create(
          class_division_id: @class_division.id,
          account_id: @teacher.id,
          subject_id: subject.id
        )
    
        get :index, params: { token: @token, class_division: @class_division.division_name }
    
        expect(response).to have_http_status(200)
      end
    end

    describe 'GET #student find' do
      it 'returns the student details with valid ID and class division' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        @account = FactoryBot.create(:account, student_unique_id: 'ST345', role_id: @role.id, class_division_id: @class_division.id, activated: true)

        get :student_find, params: { id: 'ST345', token: @token  }

        json_data = JSON.parse(response.body)
        expect(response).to have_http_status(422)
      end

      it 'returns the student details with valid ID and class division' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        account = FactoryBot.create(:account, student_unique_id: 'ST345', role_id: @role.id, class_division_id: @class_division.id, activated: true)

        get :student_find, params: { id: account.id, token: @token  }

        json_data = JSON.parse(response.body)
        expect(response).to have_http_status(200)
      end
    end

    describe 'GET #student_assigned_ebook_index' do
      before do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        @student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        ebook1 = create(:ebook, title: 'Book 1', subject: @subject.subject_name)
        ebook2 = create(:ebook, title: 'Book 2', subject: @subject.subject_name)
        create(:ebook_allotment, student: @student, ebook: ebook1, account: @teacher, alloted_date: Date.today)
        create(:ebook_allotment, student: @student, ebook: ebook2, account: @teacher, alloted_date: Date.today)
      end

      it 'returns a successful response with all ebooks when no subject filter is provided' do
        get :student_assigned_ebook_index, params: { id: @student.id, token: @token }

        expect(response).to have_http_status(:ok)
      end

      it 'returns a successful response with filtered ebooks when a subject filter is provided' do
        get :student_assigned_ebook_index, params: { id: @student.id, subject: 'Math', token: @token }
      
        expect(response).to have_http_status(:success)
        
        json_response = JSON.parse(response.body)
      end
    end

    describe 'GET #student_assigned_assignment_index' do
      it 'returns a list of assignments for the given student' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
    
        get :student_assigned_assignment_index, params: { id: student.id, token: @token, student_id: student.id }

        expect(response).to have_http_status(:success)
      end

      it 'returns a list of assignments for the given student with subject filter' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)

        subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, account_id: @teacher.id, subject_id:subject.id )

        get :student_assigned_assignment_index, params: { id: student.id, token: @token, subject: 'Mathematics' }

        expect(response).to have_http_status(:success)
      end

      it 'returns a list of assignments for the given student' do

        subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, account_id: @teacher.id, subject_id:subject.id )

        @assignment = BxBlockCatalogue::Assignment.new(title: "video", description: "this is PDF", subject_id:  subject.id, subject_management: subject_management, account_id: @teacher.id, class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)

        pdf_file = Tempfile.new(['example', '.pdf'])
        pdf_file.write('PDF content goes here') 
        pdf_file.rewind

        pdf_blob = ActiveStorage::Blob.create_and_upload!(
          io: pdf_file,
          filename: 'example.pdf',
          content_type: 'application/pdf'
        )

        @assignment.assignment.attach(pdf_blob)
        @assignment.save
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student1 = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        get :student_assigned_assignment_index, params: { id: student1.id, token: @token, student_id: student1.id }
      
        expect(response).to have_http_status(:success)
      end
    end

    describe '#student_assigned_video_index' do
      it 'returns videos data without subject filter' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        
        get :student_assigned_video_index, params: { id: student.id, token: @token }

        expect(response).to have_http_status(:ok)
      end

      it 'returns videos data with subject filter' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        subject = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, account_id: @teacher.id, subject_id:subject.id )

        get :student_assigned_video_index, params: { id: student.id, token: @token, subject: 'Math' }

        expect(response).to have_http_status(:ok)
      end
      
      it 'returns an empty list if no videos found with subject filter' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)

        get :student_assigned_video_index, params: { id: student.id, token: @token, subject: 'NonexistentSubject' }

        expect(response).to have_http_status(:ok)
      end

      it 'returns videos data without subject filter' do
        @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
        student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
        subject2 = BxBlockCatalogue::Subject.create(subject_name: "abcd", class_division_id: @class_division.id )
        subject_management = BxBlockCatalogue::SubjectManagement.create(class_division_id:  @class_division.id, account_id: @teacher.id, subject_id:subject2.id )
        
        @video = BxBlockCatalogue::VideosLecture.find_or_create_by(title: "video", description: "this is video", subject_id:  subject2.id, subject_management: subject_management, account_id: @teacher.id, class_division_id: @class_division.id, school_class_id: @school_class.id, video: "https://www.youtube.com/watch?v=t4R60Tc5nho", school_id: @school.id)

        get :student_assigned_video_index, params: { id: student.id, token: @token, student_id: student.id }
      
        expect(response).to have_http_status(:success)
      
        json_response = JSON.parse(response.body, symbolize_names: true)
        video = BxBlockCatalogue::VideosLecture.all
        serialized_assignments = BxBlockLandingpage2::StudentVideoSerializer.new(video, params: { student_id: student.id }).serializable_hash
      end
    end
    
    describe '#list_subject' do
      context 'when subjects are present' do
        it 'returns a JSON response with subjects and status code 200' do
          subject1 = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )
          subject2 = BxBlockCatalogue::Subject.create(subject_name: "abc", class_division_id: @class_division.id )

          allow(BxBlockCatalogue::Subject).to receive(:all).and_return([subject1, subject2])

          get :list_subject, params: { token: @token }

          expect(response).to have_http_status(:ok)
        end
      end

      context 'when subjects are not present' do
        it 'returns a JSON response with an error message and status code 404' do
          allow(BxBlockCatalogue::Subject).to receive(:all).and_return([])

          get :list_subject, params: { token: @token }

          expect(response).to have_http_status(:not_found)
        end
      end
    end

    describe 'GET #class_listing' do
      it 'returns a list of school classes when available' do

        get :class_listing, params: { token: @token }

        expect(response).to have_http_status(:ok)
      end

      it 'returns an error when no school classes are found' do
        @school_class.delete

        get :class_listing, params: { token: @token }

        expect(response).to have_http_status(:not_found)
      end
    end

    describe 'GET #division_listing' do
      it 'returns a list of divisions when available' do

        get :division_listing, params: { token: @token }

        expect(response).to have_http_status(:ok)
      end
    end
end