# spec/controllers/catalogues_controller_spec.rb
require 'rails_helper'

RSpec.describe BxBlockCatalogue::CataloguesController, type: :controller do

  let(:catalogue) { instance_double(BxBlockCatalogue::Catalogue) }
  let(:error_serializer) { instance_double(BxBlockCatalogue::ErrorSerializer) }
  let(:catalogue_serializer) { instance_double(BxBlockCatalogue::CatalogueSerializer) }
  before(:each) do
    @teacher_role = BxBlockRolesPermissions::Role.find_or_create_by(name: 'Teacher')
    @school = FactoryBot.create(:school, name: 'BGPSIC', phone_number: 7890654551)    
    @teacher = FactoryBot.create(:account, role_id: @teacher_role.id, school_id: @school.id)
    @teacher_token = BuilderJsonWebToken::JsonWebToken.encode(@teacher.id)
  end

  describe 'GET #index' do
    it 'returns a list of catalogues' do
      get :index, params: {token: @teacher_token}
      expect(response).to have_http_status(200)
      expect(response.body).to include("data")
    end
  end

  describe 'POST #create' do
    let(:catalogue_params) { { name: "New Catalogue", price: 100.0 , token: @teacher_token} }

    before do
      allow(BxBlockCatalogue::Catalogue).to receive(:new).and_return(catalogue)
      allow(catalogue).to receive(:save).and_return(true)
      allow(BxBlockCatalogue::CatalogueSerializer).to receive(:new).and_return(catalogue_serializer)
      allow(catalogue_serializer).to receive(:serializable_hash).and_return({})
    end

    context 'when the catalogue is created successfully' do
      it 'returns created status' do
        post :create, params: catalogue_params
        expect(response).to have_http_status(:created)
        expect(response.body).to include("")
      end
    end

    context 'when catalogue creation fails' do
      before do
        allow(catalogue).to receive(:save).and_return(false)
        allow(BxBlockCatalogue::ErrorSerializer).to receive(:new).with(catalogue).and_return(error_serializer)
        allow(error_serializer).to receive(:serializable_hash).and_return({})
      end

      it 'returns error status' do
        post :create, params: catalogue_params
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("")
      end
    end
  end

  describe 'GET #show' do
    let(:catalogue_id) { 1 }

    before do
      allow(BxBlockCatalogue::Catalogue).to receive(:find_by).with(id: catalogue_id.to_s).and_return(catalogue)
      allow(BxBlockCatalogue::CatalogueSerializer).to receive(:new).and_return(catalogue_serializer)
      allow(catalogue_serializer).to receive(:serializable_hash).and_return({})
    end

    context 'when catalogue exists' do
      it 'returns 200 status' do
        get :show, params: { id: catalogue_id, token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("")
      end
    end

    context 'when catalogue does not exist' do
      before do
        allow(BxBlockCatalogue::Catalogue).to receive(:find_by).with(id: catalogue_id.to_s).and_return(nil)
      end

      it 'returns not found status' do
        get :show, params: { id: catalogue_id, token: @teacher_token }
        expect(response).to have_http_status(:not_found)
        expect(response.body).to include("message")
      end
    end
  end

  describe 'PUT #update' do
    let(:catalogue_params) { { name: "Updated Catalogue", price: 120.0, token: @teacher_token} }
    let(:catalogue_id) { 1 }

    before do
      allow(BxBlockCatalogue::Catalogue).to receive(:find_by).with(id: catalogue_id.to_s).and_return(catalogue)
    end

    context 'when update is successful' do
      before do
        allow(catalogue).to receive(:update).and_return(true)
        allow(BxBlockCatalogue::CatalogueSerializer).to receive(:new).and_return(catalogue_serializer)
        allow(catalogue_serializer).to receive(:serializable_hash).and_return({})
      end

      it 'returns success status' do
        put :update, params: { id: catalogue_id }.merge(catalogue_params)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("")
      end
    end

    context 'when update fails' do
      before do
        allow(catalogue).to receive(:update).and_return(false)
        allow(BxBlockCatalogue::ErrorSerializer).to receive(:new).with(catalogue).and_return(error_serializer)
        allow(error_serializer).to receive(:serializable_hash).and_return({})
      end

      it 'returns 402 status' do
        put :update, params: { id: catalogue_id }.merge(catalogue_params)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("")
      end
    end
  end

  describe 'DELETE #destroy' do
    let(:catalogue_id) { 1 }

    before do
      allow(BxBlockCatalogue::Catalogue).to receive(:find_by).with(id: catalogue_id.to_s).and_return(catalogue)
    end

    context 'when the catalogue is deleted successfully' do
      before do
        allow(catalogue).to receive(:destroy).and_return(true)
      end

      it 'returns ok status' do
        delete :destroy, params: { id: catalogue_id, token: @teacher_token}
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("")
      end
    end

    context 'when the catalogue deletion fails' do
      before do
        allow(catalogue).to receive(:destroy).and_return(false)
        allow(BxBlockCatalogue::ErrorSerializer).to receive(:new).with(catalogue).and_return(error_serializer)
        allow(error_serializer).to receive(:serializable_hash).and_return({})
      end

      it 'returns unprocessable entity status' do
        delete :destroy, params: { id: catalogue_id ,  token: @teacher_token}
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("")
      end
    end

    context 'when catalogue does not exist' do
      before do
        allow(BxBlockCatalogue::Catalogue).to receive(:find_by).with(id: catalogue_id.to_s).and_return(nil)
      end

      it 'returns not found status' do
        delete :destroy, params: { id: catalogue_id ,  token: @teacher_token}
        expect(response).to have_http_status(:not_found)
        expect(response.body).to include("")
      end
    end
  end
end
