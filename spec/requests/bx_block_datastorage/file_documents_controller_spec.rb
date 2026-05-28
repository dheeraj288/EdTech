require 'rails_helper'

RSpec.describe BxBlockDatastorage::FileDocumentsController, type: :controller do
  before(:each) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @account = FactoryBot.create(:account, role_id: @role.id, full_phone_number: "8777654323", student_unique_id: "SA345", activated: true)
    @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
  end

  let!(:file_document) { create(:file_document, account_id: @account.id) }

  before do
    allow(controller).to receive(:current_user).and_return(@account)
    allow(controller).to receive(:validate_json_web_token).and_return(true)
    allow(BxBlockDatastorage::FileDocumentSerializer).to receive(:new).and_return(double(serializable_hash: { data: [{ id: file_document.id, title: file_document.title }] }))
  end

  describe 'POST #create' do
    context 'with valid params' do
      let(:valid_params) do
        {
          file_document: {
            title: 'Sample Document Title',
            description: 'A test file document',
            document_type: 'document'
          }
        }
      end

      it 'creates a new file document' do
        post :create, params: valid_params
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data'].first['title']).to eq('Sample Document Title')
      end
    end

    context 'with invalid params' do
      let(:invalid_params) do
        {
          file_document: {
            title: '',
            description: 'A test file document',
            document_type: 'document'
          }
        }
      end

      it 'does not create a file document' do
        post :create, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['errors'].first['title']).to include("can't be blank")
      end
    end
  end

  describe 'GET #index' do
    context 'when file documents are present' do
      it 'returns a list file documents' do
        get :index
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data']).not_to be_empty
      end
    end

    context 'when no file documents are present' do
      before do
        file_document.destroy
      end
      it 'returns a message indication no documents found' do
        get :index
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['message']).to eq("Translation missing: en.file_document_not_found")
      end
    end
  end

  describe 'GET #show' do
    context 'when file documents exists' do
      it 'returns the file document' do
        get :show, params: { id: file_document.id }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data'].first['id']).to eq(file_document.id)
      end
    end

    context 'when file documents does not exists' do
      it 'returns not found message' do
        get :show, params: { id: -1 }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['message']).to be_present
      end
    end
  end

  describe 'DELETE #destroy' do
    context 'when file document exists' do
      it 'delete the file document' do
        delete :destroy, params: { id: file_document.id }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['message']).to eq("File document successfully removed")
      end
    end

    context 'when does not exists file document' do
      it 'returns a not found messages' do
        delete :destroy, params: { id: -1 }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['message']).to eq("Translation missing: en.file_document_not_found")
      end
    end
  end
end