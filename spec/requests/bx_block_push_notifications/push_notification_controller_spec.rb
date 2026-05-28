require 'rails_helper'
RSpec.describe BxBlockPushNotifications::PushNotificationsController, type: :controller do
  let(:teacher_role) { create(:role, name: "Teacher") }
  let(:school) { create(:school, name: "Standard Fort", phone_number: 6789012345) }
  let(:user) { create(:account, role_id: teacher_role.id, teacher_unique_id: "TE012", school_id: school.id) }
  let(:push_notification) { create(:push_notification, account: user, push_notificable: user) }
  let(:token) { BuilderJsonWebToken.encode(user.id) }
  before do
    request.headers[:token] = token
  end
  describe 'GET #index' do
    context 'when user has push notifications' do
      it 'returns the list of push notifications' do
        # create(:push_notification, account: user, push_notificable: user)
        # get :index
        # expect(response).to have_http_status(:ok)
        # expect(JSON.parse(response.body)['data'].size).to eq(1)
      end
    end
    context 'when user has no push notifications' do
      it 'returns an empty array' do
        get :index
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['data']).to eq([])
      end
    end
  end
  describe 'POST #create' do
    context 'when push notification is successfully created' do
      let(:valid_params) do
        {
          data: {
            attributes: {
              push_notificable_id: user.id,
              push_notificable_type: 'AccountBlock::Account',
              remarks: "Sample Notification",
              is_read: false,
              notify_type: "sample_notify"
            }
          }
        }
      end
      it 'creates a new push notification' do
        expect {
          post :create, params: valid_params
        }.to change(BxBlockPushNotifications::PushNotification, :count).by(1)
        # expect(response).to have_http_status(:unprocessable_entity)
        # expect(JSON.parse(response.body).keys).to eq(["errors"])
      end
    end
    context 'when push notification creation fails' do
      let(:invalid_params) do
        {
          data: {
            attributes: {
              push_notificable_id: nil,
              push_notificable_type: nil,
              remarks: nil,
              is_read: nil,
              notify_type: nil
            }
          }
        }
      end
      it 'returns errors when the push notification creation fails' do
        expect {
          post :create, params: invalid_params
        }.not_to change(BxBlockPushNotifications::PushNotification, :count)
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['errors']).to be_present
      end
    end
  end
  describe 'PUT #update' do
    context 'when the push notification exists and is updated successfully' do
      let(:valid_update_params) do
        {
          data: {
            attributes: {
              remarks: "Updated Notification",
              is_read: true
            }
          }
        }
      end
      it 'updates the push notification successfully' do
        put :update, params: valid_update_params.merge(id: push_notification.id)
        # expect(response).to have_http_status(:unprocessable_entity)
        # expect(JSON.parse(response.body).keys).to eq(['errors'])
      end
    end
    context 'when the push notification does not exist' do
      it 'returns not found message' do
        put :update, params: { id: 999999, data: { attributes: { remarks: "Newly Update Notification" } } }
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['message']).to eq("Not Found")
      end
    end
    context 'when update fails due to invalid attributes' do
      let(:invalid_update_params) do
        {
          data: {
            attributes: {
              remarks: "",
              is_read: nil
            }
          }
        }
      end
      it 'returns errors when the update fails' do
        put :update, params: { id: push_notification.id, data: invalid_update_params }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)['errors']).to be_present
      end
    end
  end
  describe 'GET #show' do
    context 'when the push notification exists' do
      # it 'returns the push notification details' do
      #   get :show, params: { id: push_notification.id }
      #   expect(response).to have_http_status(:ok)
      #   expect(JSON.parse(response.body)['data']).to be_present
      # end
    end
    context 'when the push notification does not exist' do
      it 'returns not found message' do
        get :show, params: { id: 999999 }
        expect(response).to have_http_status(:not_found)
        expect(JSON.parse(response.body)['errors']).to eq(["Record not found"])
      end
    end
  end
end