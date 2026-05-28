require 'rails_helper'

RSpec.describe BxBlockDownload::DownloadablesController, type: :controller do
before do
  role = BxBlockRolesPermissions::Role.find_or_create_by(name: "group_admin")
  school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
  @user = FactoryBot.create(:account, school_id: school.id, role_id: role.id, activated: true) 
  @image =  fixture_file_upload('spec/fixtures/file/logo.jpeg', 'image/jpeg')
  @downloadable = BxBlockDownload::Downloadable.new(reference_id: @user.id, reference_type: @user.class) # Ensure a downloadable is created
  @downloadable.files.attach(@image)
  @downloadable.save
  @new_down =  BxBlockDownload::Downloadable.new(reference_id: @user.id, reference_type: @user.class)
  @token = BuilderJsonWebToken.encode(@user.id)
  request.headers['Authorization'] = "Bearer #{@token}"

  DOWNLOADABLE_NOT_FOUND = 'Downloadable not found.'
end

  describe 'POST #upload' do
    context 'with valid files' do
      it 'uploads the files and returns success message' do
        post :upload, params: { files: [@image,@image,@image,@image], reference_id: 70000000, reference_type: @new_down.reference_type ,token: @token}
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['message']).to eq('File/s uploaded successfully.')
      end
    end

    context 'without files' do
      it 'returns a bad request when no file is selected' do
        post :upload, params: { reference_id: 1, reference_type: 'BxBlockReference',token: @token }
        expect(response).to have_http_status(:bad_request)
        expect(JSON.parse(response.body)['message']).to eq('File not selected.')
      end
    end
  end

  describe 'GET #view_downloadables' do
    context 'when downloadable exists' do
      it 'returns the downloadable' do
        get :view_downloadables, params: { reference_id: @downloadable.reference_id, reference_type: @downloadable.reference_type ,token: @token}
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['downloadable']).to be_present
      end
    end

    context 'when downloadable do not exist' do
      it 'returns not found' do
        get :view_downloadables, params: { reference_id: 999, reference_type: 'NonExistentType', token: @token }
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['errors']['message']).to eq(DOWNLOADABLE_NOT_FOUND)
      end
    end
  end

  describe 'GET #download' do
    context 'when file does not exist' do
      it 'returns file not found error' do
        get :download, params: { reference_id: @downloadable.reference_id, reference_type: @downloadable.reference_type, file_id: 999 , token: @token}
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['message']).to eq('File with id 999 not found.')
      end
    end

    context 'when downloadable does not exist' do
      it 'returns downloadable not found error' do
        get :download, params: { reference_id: 999, reference_type: 'BxBlockReference', file_id: 999 , token: @token}
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)["errors"]["message"]).to eq(DOWNLOADABLE_NOT_FOUND)
      end
    end
  end

  describe 'DELETE #destroy' do
    context 'when downloadable exists' do
      it 'deletes the downloadable' do
        delete :destroy, params: { reference_id: @downloadable.reference_id, reference_type: @downloadable.reference_type, token: @token }
        expect(response).to have_http_status(:ok)
        expect(response.body).not_to be_empty
      end
    end

    context 'when downloadable does not exists' do
      it 'returns downloadable not found error' do
        delete :destroy, params: { reference_id: 999, reference_type: 'NonExistentType', token: @token  }
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['errors']['message']).to eq(DOWNLOADABLE_NOT_FOUND)
      end
    end
  end

  describe 'DELETE #delete_file' do
    context 'when file does not exist' do
      it 'returns file not found error' do
        delete :delete_file, params: { reference_id: @downloadable.reference_id, reference_type: @downloadable.reference_type, file_id: 999 , token: @token}      
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['message']).to eq('File with id 999 not found.')
      end
    end
  end
end
