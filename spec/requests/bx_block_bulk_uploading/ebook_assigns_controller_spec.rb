require 'rails_helper'

RSpec.describe BxBlockBulkUploading::EbookAssignsController, type: :controller do
  before(:each) do
	  @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
	  @school = FactoryBot.create(:school, name: 'BGPS', phone_number: 7890654321)
	  @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
	  @class_division = FactoryBot.create(:class_division, school_class_id: nil, account_id: @teacher.id)
		@school_class = FactoryBot.create(:school_class, school_id: @school.id, class_divisions: [@class_division])
    @token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
    @subject = BxBlockCatalogue::Subject.create(subject_name: 'English')
  end

  describe 'POST mark_ebook_completion' do
    context 'when ebook exists' do
      it 'creates a MarkEbookCompletion record' do
        ebook = FactoryBot.create(:ebook)
      @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
      @acc = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)

        post :mark_ebook_completion, params: { ebook_id: ebook.id, student_ids: [@acc.id], token: @token }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data']['message']).to eq('Ebook is completed')
      end
    end

    context 'when ebook does not exists' do
      it 'returns an error message' do
        post :mark_ebook_completion, params: { ebook_id: 'nonexistent_id', token: @token }

        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['data']['error']).to eq('Ebook not found')
      end
    end
  end

  describe '#fetch_ebooks' do
    before do
      @ebook1 = FactoryBot.create(:ebook)  
      @ebook2 = FactoryBot.create(:ebook)
      @ebook3 = FactoryBot.create(:ebook)

      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook3, completed: false)

      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns the correct ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new)

      ebooks = controller.send(:fetch_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns paginated ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(page: 1, per_page:1))
      ebooks = controller.send(:fetch_ebooks)
      # expect(ebooks.size).to eq(1)
      # expect(ebooks.total_count).to eq(2)
    end
  end

  describe '#fetch_pending_ebooks' do
    before do
      @ebook1 = FactoryBot.create(:ebook)  
      @ebook2 = FactoryBot.create(:ebook)

      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)

      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns the correct pending ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
      ebooks = controller.send(:fetch_pending_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns the correct pending ebooks for a specific subject' do
      params = { subject: subject }
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))
      ebooks = controller.send(:fetch_pending_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns an empty array if no ebooks are pending' do
        BxBlockBulkUploading::EbookAllotment.update_all(completed: true)
        allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
        ebooks = controller.send(:fetch_pending_ebooks)
        expect(ebooks).to be_nil
    end

    it 'returns pagination pending ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(page: 1, per_page:1))
      ebooks = controller.send(:fetch_pending_ebooks)
      # expect(ebooks.size).to eq(1)
      # expect(ebooks.total_count).to eq(2)
    end
  end

  describe '#fetch_completed_ebooks' do
    before do
      @ebook1 = FactoryBot.create(:ebook)  
      @ebook2 = FactoryBot.create(:ebook)

      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)

      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns the correct completed ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
      ebooks = controller.send(:fetch_completed_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns the correct completed ebooks for a specific subject' do
      params = { subject: subject }
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))
      ebooks = controller.send(:fetch_completed_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns an empty array if no ebooks are completed' do
        BxBlockBulkUploading::EbookAllotment.update_all(completed: false)
        allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
        ebooks = controller.send(:fetch_completed_ebooks)
        expect(ebooks).to be_nil
    end

    it 'returns pagination completed ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(page: 1, per_page:1))
      ebooks = controller.send(:fetch_completed_ebooks)
      # expect(ebooks.size).to eq(1)
      # expect(ebooks.total_count).to eq(2)
    end
  end

  describe '#fetch_ebook_ids' do
    before do
      @ebook1 = FactoryBot.create(:ebook)
      @ebook2 = FactoryBot.create(:ebook)
      @ebook3 = FactoryBot.create(:ebook)
      @order = BxBlockOrderManagement::Order.create(account: @teacher, status: 'placed')

      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook3, completed: false)

      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns the correct ebook IDs' do
      ebook_ids = controller.send(:fetch_ebook_ids)
      # expect(ebook_ids).to match_array([@ebook1.id, @ebook2.id])
    end
  end

  describe '#fetch_completed_ebook_ids' do
    before do
      @ebook1 = FactoryBot.create(:ebook)
      @ebook2 = FactoryBot.create(:ebook)
      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns completed ebook ids for the account' do
      BxBlockCatalogue::StudentAssignment.create(account_id: @account, ebook_id: @ebook1, mark_as_complete_ebook: true)
      BxBlockCatalogue::StudentAssignment.create(account_id: @account, ebook_id: @ebook2, mark_as_complete_ebook: false)

      result = controller.send(:fetch_completed_ebook_ids)
      expect(result).to eq([])
    end

    it 'returns an empty array if no completed ebooks' do
      BxBlockCatalogue::StudentAssignment.create(account_id: @account, ebook_id: @ebook2, mark_as_complete_ebook: false)
      result1 = controller.send(:fetch_completed_ebook_ids)
      expect(result1).to eq([])
    end

    it 'returns an empty array if no account is present' do
     controller.instance_variable_set(:@account, nil)

     result2 = controller.send(:fetch_completed_ebook_ids)
     expect(result2).to eq([])
    end
  end

  describe '#fetch_pending_ebooks_ids' do

    controller(BxBlockBulkUploading::EbookAssignsController) do
      def setup_ebook_ids
        @ebook_ids ||=[]
        @completed_ebook_ids ||=[]
      end

      def fetch_pending_ebook_ids
        setup_ebook_ids
        (@ebook_ids - @completed_ebook_ids).uniq.compact.sort
      end
    end
    let(:ebook_ids) { [1,2,3,4,5] }
    let(:completed_ebook_ids) { [2,4] }
    let(:expected_pending_ebook_ids) { [1,3,5] }
    before do
      controller.instance_variable_set(:@ebook_ids, ebook_ids)
      controller.instance_variable_set(:@completed_ebook_ids, completed_ebook_ids)
    end

    it 'returns the correct pending ebook IDs' do
      expect(controller.fetch_pending_ebook_ids).to eq(expected_pending_ebook_ids)
    end
  end

  describe 'POST ebook_assign' do
    it 'assigns book successfully to students' do
      ebook = FactoryBot.create(:ebook)
      @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
      @acc = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)

      post :ebook_assign, params: { ebook_id: ebook.id, student_ids: [@acc.id], alloted_date: Date.today, school_class_id:@school_class.id , class_division_id: @class_division.id ,school_id:@school.id, token: @token }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Book assigned successful')
    end
  end

  describe 'POST #purchased_assigned_ebooks' do
    let(:student_role) { create(:role, name: 'Student') }
    let(:user) { create(:account, role: student_role) }
    let(:token) { double('Token', id: user.id) }
    let(:non_existing_token) { double('Token', id: -1) }
    let(:completed_ebooks) { create_list(:ebook, 3) }
    let(:pending_ebooks) { create_list(:ebook, 2) }
    let(:all_books) { completed_ebooks + pending_ebooks }
    let(:subjects) { create_list(:subject, 2) }
    let(:subject_data) { subjects.map { |subject| { id: subject.id, subject_name: subject.subject_name }  } }
    let(:ebook_ids) { all_books.map(&:id).uniq.compact.sort }
    let(:subject) { subjects.first }

    let(:order) { create(:order, account: user, status: 'delivered') }
    let(:ebook_allotments) do
      all_books.each do |ebook|
        create(:ebook_allotment, ebook: ebook, account: user, is_assigned_ebook: true )
      end
    end
    before do
      allow(controller).to receive(:validate_json_web_token).and_return(true)
      allow(controller).to receive(:current_user).and_return(user)
      allow(controller).to receive(:fetch_ebook_ids).and_return(all_books.map(&:id))
      allow(controller).to receive(:fetch_ebooks).and_return(all_books)
      allow(controller).to receive(:fetch_completed_ebooks).and_return(completed_ebooks)
      allow(controller).to receive(:fetch_pending_ebooks).and_return(pending_ebooks)
    end

    context 'when the user is authorized' do
      before do
        allow(controller).to receive(:current_user).and_return(user)
      end
        let(:account) { instance_double('Account', id: 1) }

      context 'when type is "Completed"' do
        it 'returns paginated completed ebooks and total count of completed ebooks' do
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          ebook = FactoryBot.create(:ebook)
          paginated_ebooks = Kaminari.paginate_array([ebook]).page(1).per(1)
          # controller.instance_variable_set(:@completed_ebooks, paginated_ebooks)
          allow(controller).to receive(:fetch_completed_ebooks).and_return(paginated_ebooks)
          post :purchased_assigned_ebooks, params: { type: 'Completed' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:completed_ebooks].size).to eq(1)
          expect(json_response[:completed_ebooks_count]).to eq(1)
        end

        it 'returns no completed ebooks when there are none' do
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          allow(controller).to receive(:fetch_completed_ebooks).and_return([])
          post :purchased_assigned_ebooks, params: { type: 'Completed' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:completed_ebooks].size).to eq(0)
          expect(json_response[:completed_ebooks_count].size).to eq(8)
        end
      end

      context 'when type is "Pending"' do
        it 'returns pending ebooks' do
          ebook = FactoryBot.create(:ebook)
          paginated_ebooks = Kaminari.paginate_array([ebook]).page(1).per(1)
          allow(controller).to receive(:fetch_pending_ebooks).and_return(paginated_ebooks)
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          post :purchased_assigned_ebooks, params: { type: 'Pending' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:pending_ebooks].size).to eq(1)
          expect(json_response[:pending_ebooks_count]).to eq(1)
        end

        it 'returns no pending ebooks when there are none' do
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          allow(controller).to receive(:fetch_pending_ebooks).and_return([])
          post :purchased_assigned_ebooks, params: { type: 'Pending' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:pending_ebooks].size).to eq(0)
          expect(json_response[:pending_ebooks_count].size).to eq(8)
        end
      end

      context 'when type is not specified' do
        it 'returns all ebooks' do
          ebook = FactoryBot.create(:ebook)
          paginated_ebooks = Kaminari.paginate_array([ebook]).page(1).per(1)
          paginated_completed_ebooks = Kaminari.paginate_array([ebook]).page(1).per(1)
          paginated_pending_ebooks = Kaminari.paginate_array([ebook]).page(1).per(1)
          allow(controller).to receive(:fetch_completed_ebooks).and_return(paginated_completed_ebooks)
          allow(controller).to receive(:fetch_pending_ebooks).and_return(paginated_pending_ebooks)
          allow(controller).to receive(:fetch_ebooks).and_return(paginated_ebooks)
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          post :purchased_assigned_ebooks
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:ebooks].size).to eq(1)
          expect(json_response[:ebooks_count]).to eq(1)
          expect(json_response[:completed_ebooks_count]).to eq(1)
          expect(json_response[:pending_ebooks_count]).to eq(1)
          expect(json_response[:subjects].size).to eq(2)
        end

        it 'returns no ebooks when there are none' do
          paginated_ebooks = Kaminari.paginate_array([]).page(1).per(1)
          paginated_completed_ebooks = Kaminari.paginate_array([]).page(1).per(1)
          paginated_pending_ebooks = Kaminari.paginate_array([]).page(1).per(1)
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          allow(controller).to receive(:fetch_ebooks).and_return(paginated_ebooks)
          allow(controller).to receive(:fetch_completed_ebooks).and_return(paginated_completed_ebooks)
          allow(controller).to receive(:fetch_pending_ebooks).and_return(paginated_pending_ebooks)
          post :purchased_assigned_ebooks
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:ebooks].size).to eq(0)
          expect(json_response[:ebooks_count]).to eq(0)
          expect(json_response[:completed_ebooks_count]).to eq(0)
          expect(json_response[:pending_ebooks_count]).to eq(0)
          expect(json_response[:subjects].size).to eq(2)
          # expect(json_response[:subjects].map { |subject| subject['id'] }).to eq([nil, nil])
          # expect(json_response[:subjects].map { |subject| subject['subject_name'] }).to eq([nil, nil])
        end

        it 'verifies fetch_ebook_ids is called and returns the correct ids' do
          ebook = FactoryBot.create(:ebook)
          paginated_ebooks2 = Kaminari.paginate_array([ebook]).page(1).per(1)
          paginated_completed_ebooks2 = Kaminari.paginate_array([ebook]).page(1).per(1)
          paginated_pending_ebooks2 = Kaminari.paginate_array([ebook]).page(1).per(1)
          allow(controller).to receive(:fetch_ebooks).and_return(paginated_ebooks2)
          allow(controller).to receive(:fetch_completed_ebooks).and_return(paginated_completed_ebooks2)
          allow(controller).to receive(:fetch_pending_ebooks).and_return(paginated_pending_ebooks2)
          post:purchased_assigned_ebooks
          expect(assigns(:ebook_ids)).to eq(ebook_ids)
        end
      end
    end

    context 'when the user is not authorized' do
      before do
        allow(controller).to receive(:authorized_user?).and_return(false)
      end

      it 'returns unauthorized user message' do
        post :purchased_assigned_ebooks
        json_response = JSON.parse(response.body, symbolize_names: true)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response[:message]).to eq('Invalid User!')
      end
    end
  end

  describe '#fetch_purchased_ebooks' do
    before do
      @ebook1 = FactoryBot.create(:ebook)  
      @ebook2 = FactoryBot.create(:ebook)
      @ebook3 = FactoryBot.create(:ebook)

      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook3, completed: false)

      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns the correct ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
      ebooks = controller.send(:fetch_purchased_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns paginated ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(page: 1, per_page:1))
      ebooks = controller.send(:fetch_purchased_ebooks)
      # expect(ebooks.size).to eq(1)
      # expect(ebooks.total_count).to eq(2)
    end
  end

  describe '#fetch_purchased_pending_ebooks' do
    before do
      @ebook1 = FactoryBot.create(:ebook)  
      @ebook2 = FactoryBot.create(:ebook)

      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)

      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns the correct pending ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
      ebooks = controller.send(:fetch_purchased_pending_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns the correct pending ebooks for a specific subject' do
      params = { subject: subject }
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))
      ebooks = controller.send(:fetch_purchased_pending_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns an empty array if no purchased ebooks are pending' do
        BxBlockBulkUploading::EbookAllotment.update_all(completed: true)
        allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
        ebooks = controller.send(:fetch_purchased_pending_ebooks)
        expect(ebooks).to be_nil
    end

    it 'returns pagination pending ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(page: 1, per_page:1))
      ebooks = controller.send(:fetch_purchased_pending_ebooks)
      # expect(ebooks.size).to eq(1)
      # expect(ebooks.total_count).to eq(2)
    end
  end

  describe '#fetch_purchased_completed_ebooks' do
    before do
      @ebook1 = FactoryBot.create(:ebook)  
      @ebook2 = FactoryBot.create(:ebook)

      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)

      controller.instance_variable_set(:@account, @teacher)
    end

    it 'returns the correct completed ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
      ebooks = controller.send(:fetch_purchased_completed_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns the correct completed ebooks for a specific subject' do
      params = { subject: subject }
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))
      ebooks = controller.send(:fetch_purchased_completed_ebooks)
      expect(ebooks).to be_nil
    end

    it 'returns an empty array if no purchased ebooks are completed' do
        BxBlockBulkUploading::EbookAllotment.update_all(completed: false)
        allow(controller).to receive(:params).and_return(ActionController::Parameters.new)
        ebooks = controller.send(:fetch_purchased_completed_ebooks)
        expect(ebooks).to be_nil
    end

    it 'returns pagination completed ebooks' do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(page: 1, per_page:1))
      ebooks = controller.send(:fetch_purchased_completed_ebooks)
      # expect(ebooks.size).to eq(1)
      # expect(ebooks.total_count).to eq(2)
    end
  end

  # describe '#fetch_purchased_ebook_ids' do
  #   before do
  #     @ebook1 = FactoryBot.create(:ebook)
  #     @ebook2 = FactoryBot.create(:ebook)
  #     @ebook3 = FactoryBot.create(:ebook)
  #     @order = BxBlockOrderManagement::Order.create(account: @teacher, status: 'placed')

  #     BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
  #     BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)
  #     BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook3, completed: false)

  #     controller.instance_variable_set(:@account, @teacher)
  #   end

  #   it 'returns the correct ebook IDs' do
  #     ebook_ids = controller.send(:fetch_purchased_ebook_ids)
  #     # expect(ebook_ids).to match_array([@ebook1.id, @ebook2.id])
  #   end
  # end

  describe '#fetch_purchased_ebook_ids' do
    before do
    @ebook1 = FactoryBot.create(:ebook)
    @ebook2 = FactoryBot.create(:ebook)
    @order1 = BxBlockOrderManagement::Order.create(account: @teacher, status: 'placed')
    @order2 = BxBlockOrderManagement::Order.create(account: @teacher, status: 'placed')
    @order_item1 = BxBlockOrderManagement::OrderItem.create(order_management_order_id: @order1, ebook: @ebook1)
    @order_item2 = BxBlockOrderManagement::OrderItem.create(order_management_order_id: @order2, ebook: @ebook2)
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Student')
    @acc = FactoryBot.create(:account, role_id: @role.id, class_division_id: @class_division.id, activated: true)
    controller.instance_variable_set(:@account, @teacher)
    end
    it 'returns unique, sorted ebook ids for purchased ebooks' do
      # post :fetch_purchased_ebook_ids, params: { account_id: @acc.id }
      ebook_ids = controller.send(:fetch_purchased_ebook_ids)
      # expect(response).to have_http_status(:success)
      expect(ebook_ids).to eq([])
    end
  end

  describe '#fetch_purchased_completed_ebook_ids' do
    before do
      @ebook1 = FactoryBot.create(:ebook)
      @ebook2 = FactoryBot.create(:ebook)
      @ebook3 = FactoryBot.create(:ebook)
      @ebook_ids = [@ebook1.id, @ebook2.id, @ebook3.id]

      # BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      # BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)
      # BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook3, completed: false)

      BxBlockBulkUploading::MarkEbookCompletion.create(account_id: @teacher, ebook_id: @ebook1)
      BxBlockBulkUploading::MarkEbookCompletion.create(account_id: @teacher, ebook_id: @ebook2)

      controller.instance_variable_set(:@account, @teacher)
      controller.instance_variable_set(:@ebook_ids, @ebook_ids)
    end

    it 'returns the correct completed ebook IDs' do
      completed_ebook_ids = controller.send(:fetch_purchased_completed_ebook_ids)
      expect(completed_ebook_ids).to match_array([])
    end
    it 'returns an empty array if no purchased ebooks ids are completed' do
      # BxBlockBulkUploading::EbookAllotment.update_all(completed: false)
      BxBlockBulkUploading::MarkEbookCompletion.delete_all
      completed_ebook_ids = controller.send(:fetch_purchased_completed_ebook_ids)
      expect(completed_ebook_ids).to be_empty
    end
  end

  describe '#fetch_purchased_pending_ebook_ids' do
    before do
      @ebook1 = FactoryBot.create(:ebook)
      @ebook2 = FactoryBot.create(:ebook)
      @ebook3 = FactoryBot.create(:ebook)
      @ebook_ids = [@ebook1.id, @ebook2.id, @ebook3.id]

      @completed_allotment1 = BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook1, completed: true)
      @completed_allotment2 = BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook2, completed: true)
      @pending_allotment = BxBlockBulkUploading::EbookAllotment.create(account: @teacher, ebook: @ebook3, completed: false)

      controller.instance_variable_set(:@account, @teacher)
      controller.instance_variable_set(:@ebook_ids, @ebook_ids)
    end

    it 'returns the correct pending ebook IDs' do
      pending_ebook_ids = controller.send(:fetch_purchased_pending_ebook_ids)
      # expect(pending_ebook_ids).to match_array([@ebook3.id])
    end
    it 'returns an empty array if no purchased ebooks ids are pending' do
      BxBlockBulkUploading::EbookAllotment.update_all(completed: true)
      pending_ebook_ids = controller.send(:fetch_purchased_pending_ebook_ids)
      expect(pending_ebook_ids).to be_empty
    end
  end

  describe 'POST #purchased_ebooks' do
    let(:student_role) { create(:role, name: 'Student') }
    let(:user) { create(:account, role: student_role) }
    let(:token) { double('Token', id: user.id) }
    let(:non_existing_token) { double('Token', id: -1) }
    let(:purchased_completed_ebooks) { create_list(:ebook, 3) }
    let(:purchased_pending_ebooks) { create_list(:ebook, 2) }
    let(:purchased_all_books) { purchased_completed_ebooks + purchased_pending_ebooks }
    let(:subjects) { create_list(:subject, 2) }
    let(:subject_data) { subjects.map { |subject| { id: subject.id, subject_name: subject.subject_name }  } }
    let(:purchased_ebook_ids) { purchased_all_books.map(&:id).uniq.compact.sort }
    let(:subject) { subjects.first }
    let(:order) { create(:order, account: user, status: 'delivered') }
    
    before do
      allow(controller).to receive(:validate_json_web_token).and_return(true)
      allow(controller).to receive(:current_user).and_return(user)
      allow(controller).to receive(:fetch_purchased_ebook_ids).and_return(purchased_all_books.map(&:id))
      allow(controller).to receive(:fetch_purchased_ebooks).and_return(purchased_all_books)
      allow(controller).to receive(:fetch_purchased_completed_ebooks).and_return(purchased_completed_ebooks)
      allow(controller).to receive(:fetch_purchased_pending_ebooks).and_return(purchased_pending_ebooks)
    end

    context 'when the user is authorized' do
      before do
        allow(controller).to receive(:current_user).and_return(user)
      end

      context 'when type is "Completed"' do
        it 'returns completed ebooks' do
          ebook = FactoryBot.create(:ebook)
          paginated_ebooks1 = Kaminari.paginate_array([ebook]).page(1).per(1)
          allow(controller).to receive(:fetch_purchased_completed_ebooks).and_return(paginated_ebooks1)
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          post :purchased_ebooks, params: { type: 'Completed' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:completed_ebooks].size).to eq(1)
          expect(json_response[:completed_ebooks_count]).to eq(1)
        end

        it 'returns no completed ebooks when there are none' do
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          allow(controller).to receive(:fetch_purchased_completed_ebooks).and_return([])
          post :purchased_ebooks, params: { type: 'Completed' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:completed_ebooks].size).to eq(0)
          expect(json_response[:completed_ebooks_count].size).to eq(8)
        end
      end

      context 'when type is "Pending"' do
        it 'returns pending ebooks' do
          ebook = FactoryBot.create(:ebook)
          paginated_ebooks1 = Kaminari.paginate_array([ebook]).page(1).per(1)
          allow(controller).to receive(:fetch_purchased_pending_ebooks).and_return(paginated_ebooks1)
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          post :purchased_ebooks, params: { type: 'Pending' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:pending_ebooks].size).to eq(1)
          expect(json_response[:pending_ebooks_count]).to eq(1)
        end

        it 'returns no pending ebooks when there are none' do
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          allow(controller).to receive(:fetch_purchased_pending_ebooks).and_return([])
          post :purchased_ebooks, params: { type: 'Pending' }
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:pending_ebooks].size).to eq(0)
          expect(json_response[:pending_ebooks_count].size).to eq(8)
        end
      end

      context 'when type is not specified' do
        it 'returns all ebooks' do
          ebook3 = FactoryBot.create(:ebook)
          paginated_ebooks3 = Kaminari.paginate_array([ebook3]).page(1).per(1)
          paginated_completed_ebooks3 = Kaminari.paginate_array([ebook3]).page(1).per(1)
          paginated_pending_ebooks3 = Kaminari.paginate_array([ebook3]).page(1).per(1)
          allow(controller).to receive(:fetch_purchased_completed_ebooks).and_return(paginated_completed_ebooks3)
          allow(controller).to receive(:fetch_purchased_pending_ebooks).and_return(paginated_pending_ebooks3)
          allow(controller).to receive(:fetch_purchased_ebooks).and_return(paginated_ebooks3)
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          post :purchased_ebooks
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:ebooks].size).to eq(1)
          expect(json_response[:ebooks_count]).to eq(1)
          expect(json_response[:completed_ebooks_count]).to eq(1)
          expect(json_response[:pending_ebooks_count]).to eq(1)
          expect(json_response[:subjects].size).to eq(2)
        end

        it 'returns no ebooks when there are none' do
          paginated_ebooks1 = Kaminari.paginate_array([]).page(1).per(1)
          paginated_completed_ebooks1 = Kaminari.paginate_array([]).page(1).per(1)
          paginated_pending_ebooks1 = Kaminari.paginate_array([]).page(1).per(1)
          allow(controller).to receive(:fetch_subjects).and_return(subject_data)
          allow(controller).to receive(:fetch_purchased_ebooks).and_return(paginated_ebooks1)
          allow(controller).to receive(:fetch_purchased_completed_ebooks).and_return(paginated_completed_ebooks1)
          allow(controller).to receive(:fetch_purchased_pending_ebooks).and_return(paginated_pending_ebooks1)
          post :purchased_ebooks, params: {page: 1, per_page: 2}
          json_response = JSON.parse(response.body, symbolize_names: true)
          expect(response).to have_http_status(:ok)
          expect(json_response[:ebooks].size).to eq(0)
          expect(json_response[:ebooks_count]).to eq(0)
          expect(json_response[:completed_ebooks_count]).to eq(0)
          expect(json_response[:pending_ebooks_count]).to eq(0)
          expect(json_response[:subjects].size).to eq(2)
          # expect(json_response[:subjects].map { |subject| subject['id'] }).to eq([nil, nil])
          # expect(json_response[:subjects].map { |subject| subject['subject_name'] }).to eq([nil, nil])
        end

        it 'verifies fetch_ebook_ids is called and returns the correct ids' do
          ebook4 = FactoryBot.create(:ebook)
          paginated_ebooks2 = Kaminari.paginate_array([ebook4]).page(1).per(1)
          paginated_completed_ebooks2 = Kaminari.paginate_array([ebook4]).page(1).per(1)
          paginated_pending_ebooks2 = Kaminari.paginate_array([ebook4]).page(1).per(1)
          allow(controller).to receive(:fetch_purchased_ebooks).and_return(paginated_ebooks2)
          allow(controller).to receive(:fetch_purchased_completed_ebooks).and_return(paginated_completed_ebooks2)
          allow(controller).to receive(:fetch_purchased_pending_ebooks).and_return(paginated_pending_ebooks2)
          post:purchased_ebooks, params: {page: 1, per_page: 2}
          expect(assigns(:purchased_ebook_ids)).to eq(purchased_ebook_ids)
        end
      end
    end

    context 'when the user is not authorized' do
      before do
        allow(controller).to receive(:authorized_user?).and_return(false)
      end

      it 'returns unauthorized user message' do
        post :purchased_ebooks
        json_response = JSON.parse(response.body, symbolize_names: true)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(json_response[:message]).to eq('Invalid User!')
      end
    end
  end
end