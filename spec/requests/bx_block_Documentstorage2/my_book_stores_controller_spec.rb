require 'rails_helper'

RSpec.describe BxBlockDocumentstorage2::MyBookStoresController, type: :controller do
  before(:each) do
	  @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
	  @school = FactoryBot.create(:school, name: 'BGPS', phone_number: 8765432178)
	  @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
	  @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
	  @school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division])
    @token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)

    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
    @student = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
    @studenttoken = BuilderJsonWebToken::JsonWebToken.encode(@student.id)
    @pulisher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Publisher")
    @publisher = FactoryBot.create(:account, role_id: @pulisher_role.id, full_phone_number: "7988896478", bank_account_number: "987876765656", ifsc_code: "PUBL298567")
    @publisher_token = BuilderJsonWebToken::JsonWebToken.encode(@publisher.id) 
    @subject = FactoryBot.create(:subject, subject_name: "English") 
  end

  describe '#show_subject_folders' do
    let!(:subject1) { create(:subject, subject_name: 'Math') }
    let!(:subject2) { create(:subject, subject_name: 'Science') }

    let!(:ebook1) { create(:ebook, subject: 'Math', published: true) }
    let!(:ebook2) { create(:ebook, subject: 'Math', published: true) }
    let!(:ebook3) { create(:ebook, subject: 'Science', published: true) }

    context 'when no subject param is provided' do
      before do
        get :show_subject_folders, params: { token: @studenttoken, page:1, per_page: 3}
      end

      it 'returns all subject with correct ebook counts' do
        json_response = JSON.parse(response.body)
        expect(json_response['data'].length).to eq(3)
        expect(response.body).to include('folder_image')
      end
    end

    context 'when subject param is provided' do
      before do
        get :show_subject_folders, params: { token: @studenttoken, subject: 'Math', page: 1, per_page: 10}
      end

      it 'returns only the selected subject with its ebook count' do
        json_response = JSON.parse(response.body)

        expect(json_response['data'].length).to eq(1)
        expect(response.body).to include('folder_image')
      end
    end
  end

  describe '#show_all_ebooks_for_teacher' do
    before(:each) do
      BxBlockBulkUploading::EbookAllotment.delete_all
      BxBlockBulkUploading::RemoveBook.delete_all
      BxBlockBulkUploading::Ebook.delete_all
    end

    context 'when subject parameter is provided' do
      it 'filters ebook by the provided subject and serach term' do
        subject1 = FactoryBot.create(:subject, subject_name: 'Math')
        subject2 = FactoryBot.create(:subject, subject_name: 'Science')
        ebook1 = FactoryBot.create(:ebook, title: 'Maths1', subject: 'Math', published: true)
        ebook2 = FactoryBot.create(:ebook, title: 'Science1', subject: 'Science', published: true)
        get :show_all_ebooks_for_teacher, params: { token: @token, subject: 'Math', search_term: 'Math', page: 1, per_page: 10 }
        data = JSON.parse(response.body)['all_data']
        expect(data.length).to eq(1)
        expect(data.first['title']).to eq('Maths1')
        expect(data.first['subject']).to eq('Math')
      end
    end

    context 'when subject parameter not provided' do
      before do
        BxBlockBulkUploading::EbookAllotment.delete_all
        BxBlockBulkUploading::RemoveBook.delete_all
        BxBlockBulkUploading::Ebook.delete_all
      end

      it 'returns all ebooks' do
        subject3 = FactoryBot.create(:subject, subject_name: 'Math')
        subject4 = FactoryBot.create(:subject, subject_name: 'Science')
        ebook3 = FactoryBot.create(:ebook, title: 'Maths1', subject: 'Math', published: true)
        ebook4 = FactoryBot.create(:ebook, title: 'Science1', subject: 'Science', published: true)
        get :show_all_ebooks_for_teacher, params: { token: @token, page: 1, per_page: 10 }
        data1 = JSON.parse(response.body)['all_data']
        expect(data1.length).to eq(2)
        expect(data1.map { |ebook| ebook['title'] }).to contain_exactly('Maths1', 'Science1')
      end
    end
  end

  describe '#show_folder_ebooks' do
    context 'when filtering by subject and search term' do
      it 'returns a list of ebooks filtered by subject and search term' do
        ebook1 = FactoryBot.create(:ebook, title: 'Maths', subject: 'English', author: 'John', published: true)
        ebook2 = FactoryBot.create(:ebook, title: 'Science', subject: 'English', author: 'Jane Doe', published: true)
        ebook3 = FactoryBot.create(:ebook, title: 'History', subject: 'English', author: 'Bob Smith', published: true)

        get :show_folder_ebooks, params: { token: @studenttoken, subject: 'English', search_term: 'John' }

        json_data = JSON.parse(response.body)
        expect(response).to have_http_status(:ok)
        expect(json_data['all_data'].length).to eq(1)
        expect(json_data['all_data'].first['title']).to eq('Maths')
        expect(json_data['all_data'].first['author']).to eq('John')
      end
    end

    context 'when account is a student and ebooks are allotted' do
      it 'marks the correct ebooks as assigned' do
        ebook1 = FactoryBot.create(:ebook, title: 'Maths', published: true)
        ebook2 = FactoryBot.create(:ebook, title: 'Science', published: true)
        ebook3 = FactoryBot.create(:ebook, title: 'History', published: true)

        BxBlockBulkUploading::EbookAllotment.create!(account_id: @teacher.id, student_id: @student.id, ebook_id: ebook1.id)
        BxBlockBulkUploading::EbookAllotment.create!(account_id: @teacher.id, student_id: @student.id, ebook_id: ebook3.id)

        get :show_folder_ebooks, params: { token: @studenttoken }
        json_data = JSON.parse(response.body)
        expect(response).to have_http_status(:ok)
        expect(json_data['all_data'].length).to eq(3)
        expect(json_data['all_data'].find { |ebook| ebook['title'] == 'Maths' }['assigned']).to be_truthy
        expect(json_data['all_data'].find { |ebook| ebook['title'] == 'Science' }['assigned']).to be_falsey
        expect(json_data['all_data'].find { |ebook| ebook['title'] == 'History' }['assigned']).to be_truthy
      end
    end
  end

  describe '#show_list_of_bundle' do
    it 'returns a list of bundles' do
      ebook1 = FactoryBot.create(:ebook, published: true)
      FactoryBot.create(:bundle_management, published: true, ebooks: [ebook1])
      
      get :show_bundle, params: { token: @token }

      json_data = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("bundles")
      expect(response.body).to include("total_bundle_count")
    end
  end

  
  describe '#show_list_of_ebooks' do
    it 'returns a list of ebooks based on subject and search term' do
      ebook1 = FactoryBot.create(:ebook, title: 'Maths Book', subject: @subject.subject_name, author: 'John Doe', published: true)
      ebook2 = FactoryBot.create(:ebook, title: 'Science Book', subject: @subject.subject_name, author: 'Jane Doe', published: true)
      ebook3 = FactoryBot.create(:ebook, title: 'History Book', subject: @subject.subject_name, author: 'Bob Smith', published: true)

      get :show_ebooks, params: { token: @token, subject: 'Math', search_term: 'John' }

      json_data = JSON.parse(response.body)
      expect(response).to have_http_status(:ok)
    end
  end

  describe '#show_one_book' do
    it 'returns a successful response' do
      ebook = FactoryBot.create(:ebook, published: true)
      get :show_one_book_details, params: { id: ebook.id, token: @publisher_token }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("date_assigned")
      expect(response.body).to include("pages")
      expect(response.body).to include("status")
    end

    it 'returns a successful response ebook' do
      ebook = FactoryBot.create(:ebook, published: true)

      get :show_one_book_details, params: { id: ebook.id, token: @token }

      expect(response).to have_http_status(:ok)
    end

    it 'returns a successful response ebook for student' do
      ebook = FactoryBot.create(:ebook, published: true)
      order = BxBlockOrderManagement::Order.create(account_id: @student.id, status: 'placed')
      order.order_items.create(ebook_id: ebook.id)
      get :show_one_book_details, params: { id: ebook.id, token: @studenttoken }
      expect(response.body).to include("data")
      expect(response.body).to include("ebook_purchased_status")
      expect(response).to have_http_status(:ok)
    end
  end  

  describe '#show_one_bundle' do
    it 'returns a successful response for bundle' do
      ebook2 = create(:ebook, published: true)
      bundle3 = create(:bundle_management, title: 'Bundle 2', ebooks: [ebook2])

      get :show_one_bundle_details, params: { id: bundle3.id, token: @token }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ebooks")
      expect(response.body).to include("id")
      expect(response.body).to include("total_price")
      expect(response.body).to include("description")
      expect(response.body).to include("title")
      expect(response.body).to include("books_count")
      expect(response.body).to include("board")
      expect(response.body).to include("class")
      expect(response.body).to include("cover_images")
      expect(response.body).to include("tag")
    end
  end  

end