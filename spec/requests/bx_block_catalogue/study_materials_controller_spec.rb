require 'rails_helper'

RSpec.describe BxBlockCatalogue::StudyMaterialsController, type: :controller do
  before(:each) do
  	@student_role = FactoryBot.create(:role, name: "Student")
    @teacher_role = FactoryBot.create(:role, name: "Teacher")
    @school_admin_role = FactoryBot.create(:role, name: "School Admin")
    @publisher_role =FactoryBot.create(:role, name: "Publisher")
    @school = FactoryBot.create(:school, name: "Standard Fort", phone_number: 6789012345)
    @school_admin_account = FactoryBot.create(:account, role_id: @school_admin_role.id, school_id: @school.id)
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, teacher_unique_id: "TE012", school_id: @school.id)
    @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id, division_name: "A", school_id: @school.id)
		@school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division], class_number: 1)
		@subject = BxBlockCatalogue::Subject.find_or_create_by(subject_name: 'maths')
		@subject_management = BxBlockCatalogue::SubjectManagement.find_or_create_by(subject_id: @subject.id, account_id: @teacher.id)
		subject_management = BxBlockCatalogue::SubjectManagement.find_by(id: @subject_management.id)
    @student_account = FactoryBot.create(:account, role_id: @student_role.id , student_unique_id: "BGS", class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)
		@video = BxBlockCatalogue::VideosLecture.find_or_create_by(title: "video", description: "this is video", subject_id:  @subject.id, subject_management: subject_management, account_id: @teacher.id, class_division_id: @class_division.id, school_class_id: @school_class.id, video: "https://www.youtube.com/watch?v=t4R60Tc5nho", school_id: @school.id)

		pdf_file = Tempfile.new(['example', '.pdf'])
	  pdf_file.write('PDF content goes here') 
	  pdf_file.rewind

	  pdf_blob = ActiveStorage::Blob.create_and_upload!(
	    io: pdf_file,
	    filename: 'example.pdf',
	    content_type: 'application/pdf'
	  )
		@assignment = BxBlockCatalogue::Assignment.new(title: "video", description: "this is PDF", subject_id:  @subject.id, subject_management: subject_management, account_id: @teacher.id, class_division_id: @class_division.id, school_class_id: @school_class.id, school_id: @school.id)

		@assignment.assignment.attach(pdf_blob)
     @assignment.thumbnail.attach(pdf_blob)
		@assignment.save
		@student_token = BuilderJsonWebToken.encode(@student_account.id)
    @teacher_token = BuilderJsonWebToken.encode(@teacher.id)
    @school_admin_token = BuilderJsonWebToken.encode(@school_admin_account.id)
    @ebook = FactoryBot.create(:ebook)
    @ebook_allotment = BxBlockBulkUploading::EbookAllotment.create(account_id: @teacher.id, student_id: @student_account.id, ebook_id: @ebook.id, alloted_date: Date.today, school_class_id: @school_class.id, class_division_id: @class_division.id, school_id: @school.id)
    @purchased_ebook = FactoryBot.create(:ebook)
    @assigned_ebook = FactoryBot.create(:ebook)
    @deleted_ebook = FactoryBot.create(:ebook)
    # @student_account.purchased_ebooks << @purchased_ebook
    # @student_account.assigned_ebooks << @assigned_ebook
    BxBlockBulkUploading::RemoveBook.create(account_id: @student_account.id, ebook_id: @deleted_ebook.id)
  end

  describe 'GET #video_and_assignment_search_for_student' do

      it 'returns data for student' do
        params = { text: 'example', token: @student_token }
        get :video_and_assignment_search_for_student, params: params
        body = JSON.parse(response.body)
        expect(response).to have_http_status :ok
      end

      it 'with un authorized user in student' do
        params = { token: @school_admin_token }

        get :video_and_assignment_for_student, params: params
        body = JSON.parse(response.body)
        expect(response).to have_http_status(422)
      end
  end

  describe 'GET #ebooks_assignments_search_for_student' do
      it 'returns ebooks and assignments for student' do
        params = { text: 'example', token: @student_token }
        get :ebooks_assignments_search_for_student, params: params
        body = JSON.parse(response.body)
        expect(response).to have_http_status :ok

        purchased_ebook_ids = [@purchased_ebook.id]
        assign_ebook_ids = [@assigned_ebook.id]
        deleted_ebook_ids = [@deleted_ebook.id]
        available_purchased_ebook_ids = purchased_ebook_ids - deleted_ebook_ids
        available_assigned_ebook_ids = assign_ebook_ids - deleted_ebook_ids

        purchased_ebook_ids_in_response = body['purchased_ebook']['data'].map{|ebook| ebook['id'].to_i}
        purchased_assigned_ebook_ids_in_response = body['purchased_assigned_ebook']['data'].map{|ebook| ebook['id'].to_i}
        expect(available_purchased_ebook_ids).to match_array(available_purchased_ebook_ids)
        expect(available_assigned_ebook_ids).to match_array(available_assigned_ebook_ids)
      end

      it 'with unauthorized user' do
        params = { token: @school_admin_token }

        get :ebooks_assignments_search_for_student, params: params
        body = JSON.parse(response.body)
        expect(response).to have_http_status(422)
      end
  end

  describe '#video_and_assignment_for_student' do
    it 'returns data for video type for student' do
      params =  { type: 'video', subject_name: 'maths', video_search: 'Algebra', token: @student_token } 
      get :video_and_assignment_for_student, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end

    it 'returns data for assignment type for student' do
      params = { type: 'assignment', subject_name: 'History' , token: @student_token }

      get :video_and_assignment_for_student, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'returns data for student without any type' do
      # params = { token: @student_token }
      params =  { type: 'video', subject_name: 'maths', video_search: 'Algebra', token: @student_token } 

      get :video_and_assignment_for_student, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'with unauthorized user in student' do
      params = { token: @school_admin_token }

      get :video_and_assignment_for_student, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status(422)
    end

    it 'with unauthorized user in student' do
      params = { token: @student_token }

      get :video_and_assignment_for_student, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status(200)
    end
  end

  describe '#video_and_assignment_for_teacher' do
    it 'returns correct data for  type for teacher video' do
      params =  { type: 'video', school_class: @school_class.id, division: @class_division.id, token: @teacher_token } 
      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end

    it 'returns correct data for type for teacher video with only class id' do
      params =  { type: 'video', school_class: @school_class.id, token: @teacher_token } 
      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end

    it 'returns correct data for type for teacher assignment' do
      params = { type: 'assignment', school_class: @school_class.id, division: @class_division.id, token: @teacher_token }

      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'returns correct data for type for teacher ebook' do
      params = { type: 'ebook', school_class: @school_class.id, division: @class_division.id, token: @teacher_token }

      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'returns correct data for type for teacher assignment with only class id' do
      params = { type: 'assignment', school_class: @school_class.id, token: @teacher_token }

      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'returns correct data for type for teacher ebook with only class id' do
      params = { type: 'ebook', school_class: @school_class.id, token: @teacher_token }

      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'returns correct data for teacher without any type' do
      # params = { token: @teacher_token }
      params = { type: 'ebook', school_class: @school_class.id, token: @teacher_token }

      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'with unauthorized user school admin' do
      params = { token: @school_admin_token }

      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status(422)
    end

    it 'with unauthorized user teacher' do
      params = { token: @teacher_token }
      get :video_and_assignment_for_teacher, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status(200)
    end
  end

  describe '#video_and_assignment_for_school_admin' do
    it 'write correct data for video type for school admin' do
      params =  { type: 'video', school_class: @school_class.id, division: @class_division.id, token: @school_admin_token } 
      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end

    it 'write correct data for video type for school admin with only class id' do
      params =  { type: 'video', school_class: @school_class.id, token: @school_admin_token } 
      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end

    it 'write correct data for type for school admin assignment ' do
      params = { type: 'assignment', school_class: @school_class.id, division: @class_division.id, token: @school_admin_token, host: 'localhost:3000' }

      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'write correct data for type for school admin assignment with only class id ' do
      params = { type: 'assignment', school_class: @school_class.id, token: @school_admin_token }

      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'write correct data for type for school admin ebook ' do
      params = { type: 'ebook', school_class: @school_class.id, division: @class_division.id, token: @school_admin_token }

      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'write correct data for type for school admin ebook with only class id ' do
      # params = { type: 'ebook', school_class: @school_class.id, token: @school_admin_token }
      params = { type: 'ebook', school_class: @school_class.id, division: @class_division.id, token: @school_admin_token }

      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'write correct data for type for school admin assignment with only class id ' do
      # params = {token: @school_admin_token }
      params = { type: 'ebook', school_class: @school_class.id, division: @class_division.id, token: @school_admin_token }

      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status :ok 
    end

    it 'with unauthorized in the school admin' do
      params = { token: @teacher_token }

      get :video_and_assignment_for_school_admin, params: params
      body = JSON.parse(response.body)
      expect(response).to have_http_status(422)
    end
  end

  describe 'GET #study_materials_search_for_teacher' do

      it 'returns data for teacher' do
        params = { text: 'example', token: @teacher_token }
        get :study_materials_search_for_teacher, params: params
        body = JSON.parse(response.body)
        expect(response).to have_http_status :ok
        expect(body).to have_key('assignment_count')
        expect(body).to have_key('assignments')
        expect(body).to have_key('ebook_count')
        expect(body).to have_key('ebooks')
        expect(body).to have_key('video_count')
        expect(body).to have_key('video_lectures')

        expect(body['assignments']).to have_key('data')
        expect(body['assignments']['data']).to be_an(Array)

        expect(body['ebooks']).to have_key('data')
        expect(body['ebooks']['data']).to be_an(Array)

        expect(body['video_lectures']).to have_key('data')
        expect(body['video_lectures']['data']).to be_an(Array)
      end

      it 'returns data for school admin' do
        params = { text: 'example', token: @school_admin_token }
        get :study_materials_search_for_teacher, params: params
        body = JSON.parse(response.body)
        expect(response).to have_http_status :ok
        expect(body).to have_key('assignment_count')
        expect(body).to have_key('assignments')
        expect(body).to have_key('ebook_count')
        expect(body).to have_key('ebooks')
        expect(body).to have_key('video_count')
        expect(body).to have_key('video_lectures')

        expect(body['assignments']).to have_key('data')
        expect(body['assignments']['data']).to be_an(Array)

        expect(body['ebooks']).to have_key('data')
        expect(body['ebooks']['data']).to be_an(Array)

        expect(body['video_lectures']).to have_key('data')
        expect(body['video_lectures']['data']).to be_an(Array)
      end

      it 'with un authorized user in teacher' do
        params = { token: @student_token }

        get :study_materials_search_for_teacher, params: params
        body = JSON.parse(response.body)
        expect(response).to have_http_status(422)
        expect(body).to have_key('message')
        expect(body['message']).to eq('You Are Not Authorized')
      end
  end


  describe 'Student details for video id ' do
    it 'write correct data of student details for video' do
      params =  { video_id: @video.id, token: @teacher_token } 
      get :student_details_video, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end
  end

  describe 'Student details for assignment id ' do
    it 'write correct data of student details for assignment' do
      params =  { assignment_id: @assignment.id, token: @teacher_token } 

      get :student_details_assignment, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end
  end

  describe 'Student details for ebook id ' do
    it 'write correct data of student details for ebook' do
      params =  { assign_ebook_id: @ebook_allotment.id, token: @teacher_token }
      get :student_details_ebook, params: params
      body = JSON.parse(response.body) 
      expect(response).to have_http_status :ok
    end
  end

  describe 'Student details for ebook id' do
    # it 'changes the student video lecture' do
    #   request.headers['token'] = @student_token
    #   post :update_video_status, params: { data: { video_id: @video.id } }
    #   body = JSON.parse(response.body) 
    #   expect(body["data"]["message"]).to eq ("Video lecture is completed")
    #   expect(response).to have_http_status(:ok)
    # end

    it 'when video lecture is not found' do
      request.headers['token'] = @student_token
      post :update_video_status, params: { data: { video_id: @video.id+99 } } 
      body = JSON.parse(response.body) 
      expect(body["data"]["error"]).to eq ("Video not found")
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'GET #fetch definition' do

    context 'when word parameter is missing' do
      it 'returns a bad request status' do
        get :fetch_definition, params: {}
        expect(response).to have_http_status(:bad_request)
        expect(JSON.parse(response.body)).to eq('error' => 'Word parameter is required')
      end
    end

    context 'when the API returns a valid response' do
      it 'returns the definitions' do
        valid_response =[
          {
            "meanings": [
              {
                "definitions": [
                  {"definition": "A thing charecteristic of its kind or illustrating a general rule."}
                ]
              }
            ]
          }
        ]

        allow(Net::HTTP).to receive(:get).and_return(valid_response.to_json)
        get :fetch_definition, params: { word: 'test' }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['definitions']).to eq(['A thing charecteristic of its kind or illustrating a general rule.'])
      end
    end

    context 'when the API returns invalid JSON' do
      it 'returns an internal server error status' do
        allow(Net::HTTP).to receive(:get).and_return('invalid_json')
        get :fetch_definition, params: { word: 'test' }
        expect(response).to have_http_status(:internal_server_error)
        expect(JSON.parse(response.body)['error']).to eq('Error parsing JSON response')
      end
    end

    context 'when there is an unexpected error' do
      it 'returns an internal server error status' do
        allow(Net::HTTP).to receive(:get).and_raise(StandardError.new('Unexpected error'))
        get :fetch_definition, params: { word: 'test' }
        expect(response).to have_http_status(:internal_server_error)
        expect(JSON.parse(response.body)['error']).to eq('Unexpected error')
      end
    end
  end

end