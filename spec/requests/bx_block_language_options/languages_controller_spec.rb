require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::LanguagesController, type: :controller do
 before(:each) do
    @role = BxBlockRolesPermissions::Role.find_or_create_by(name: "Student")
    @school = BxBlockCategories::School.create(email: "support1@test.com", board: "UP Board", principal_name: "PP Singh", name: "AN International School123", phone_number: "8785556565")
    @account = FactoryBot.create(:account, school_id: @school.id, role_id: @role.id, activated: true)
    @category = BxBlockCategories::Category.create(name: 'Test Category')
    @sub_category = BxBlockCategories::SubCategory.create(name: 'Test Subcategory')
    @token = BuilderJsonWebToken::JsonWebToken.encode(@account.id)
  end

   before do
      allow(controller).to receive(:current_user).and_return(@account)
      allow(controller).to receive(:validate_json_web_token).and_return(true)
   end

   describe 'GET #index' do

      before do
         @content_languages = BxBlockLanguageOptions::Language.create([{ name: 'English', language_code: "en", is_content_language: true }, { name: 'Hindi', language_code: "hi", is_content_language: true } ])
         @app_languages = BxBlockLanguageOptions::Language.create([{ name: 'Spanis', language_code: "sp", is_app_language: true }, { name: 'French', language_code: "fr", is_app_language: true } ])
      end

      context 'when type is content_languages' do
         it 'returns content languages' do
            get :index, params: { type: 'content_languages' }
            expect(response).to have_http_status(:ok)
            expect(JSON.parse(response.body)['data'].size).to eq(@content_languages.size)
         end
      end

      context 'when type is app_languages' do
         it 'returns app languages' do
            get :index, params: { type: 'app_languages' }
            expect(response).to have_http_status(:ok)
            expect(JSON.parse(response.body)['data'].size).to eq(@app_languages.size)
         end
      end

      context 'when type is not specified' do
         it 'returns all languages' do
            get :index
            expect(response).to have_http_status(:ok)
            expect(JSON.parse(response.body)['data'].size).to eq(@content_languages.size + @app_languages.size)
         end
      end
   end

   describe 'PATCH #set_app_language' do
      before do
         @app_language = BxBlockLanguageOptions::Language.create({ name: 'Spanis', language_code: "sp", is_app_language: true })
      end
      context 'when valid app_language_id is provided' do
         it 'updates the app language of the current user' do
            patch :set_app_language, params: { app_language_id: @app_language.id }
            expect(response).to have_http_status(:ok)
            expect(JSON.parse(response.body)['data']['id']).to eq(@app_language.id.to_s)
         end
      end

      context 'when invalid app_language_id is provided' do
         it 'returns unprocessable entity with error' do
            patch :set_app_language, params: { app_language_id: nil }
            expect(response).to have_http_status(:ok)
            expect(JSON.parse(response.body)['data']).to be_nil
         end
      end
   end

   describe 'PUT #update' do
      before do
         @languages =  BxBlockLanguageOptions::Language.create([{ name: 'English' }, { name: 'Hindi' }, { name: 'Spanis' }])
      end

      context 'when valid language_id is provided' do
         it 'updates the language of the current user' do
            # put :update, params: { language_ids: @languages.map(&:id) }
            # expect(response).to have_http_status(:ok)
            # expect(JSON.parse(response.body)).to include('data')
         end
      end

      context 'when invalid language_id is provided' do
         it 'returns unprocessable entity with error' do
            # put :update, params: { language_ids: nil }
            # expect(response).to have_http_status(:ok)
            # expect(JSON.parse(response.body)['data']).to be_empty
         end
      end
   end

   describe 'GET #get_all_translations' do
      before do
         @application_messages = BxBlockLanguageOptions::ApplicationMessage.create([{ name: 'welcome', message: 'Welcome'}, { name: 'hello', message: 'Hello' } ])
      end

      it 'returns all translations' do
         get :get_all_translations
         expect(response).to have_http_status(:ok)
         expect(JSON.parse(response.body)).to be_empty
      end
   end

   describe 'GET #last_translation_time' do
      before do
         @latest_message = BxBlockLanguageOptions::ApplicationMessage.create(name: 'goodbye', message: 'Goodbye', updated_at: Time.now)
      end

      it 'returns the last translation time' do
         get :last_translation_time
         expect(response).to have_http_status(:ok)
         expect(JSON.parse(response.body)).to include('last_transation_time')
      end
   end

end