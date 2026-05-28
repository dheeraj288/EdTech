require 'rails_helper'

RSpec.describe BxBlockPushNotifications::Providers::OneSignal do
  describe '.send_push_notification' do
    let(:title) { "Test Title" }
    let(:message) { "Test Message" }
    let(:user_ids) { ["user_id_1", "user_id_2"] }
    let(:app_url) { "https://example.com" }
    let(:http_double) { instance_double(Net::HTTP) }
    let(:response_double) { double('response', read_body: { "id" => "notification_id" }.to_json) }
    before do
      allow(Rails.configuration.x.push_notifications).to receive(:application_id).and_return("test_app_id")
      allow(Rails.configuration.x.push_notifications).to receive(:auth_token).and_return("test_auth_token")

      allow(Net::HTTP).to receive(:new).and_return(http_double)
      allow(http_double).to receive(:use_ssl=).with(true)
      allow(http_double).to receive(:request).and_return(response_double)
    end

    context 'when the notification is sent successfully' do
      it 'sends a push notification and returns the response' do
        response = described_class.send_push_notification(
          title: title,
          message: message,
          user_ids: user_ids,
          app_url: app_url
        )

        expect(response).to eq(JSON.parse({"id" => "notification_id"}.to_json))
      end
    end

    context 'when there is an error sending the notification' do
      before do
        allow(Net::HTTP).to receive(:new).and_raise("Network Error")
      end

      it 'raises an error for unsuccessful notification' do
        expect {
          described_class.send_push_notification(
            title: title,
            message: message,
            user_ids: user_ids,
            app_url: app_url
          )
        }.to raise_error(RuntimeError, /Network Error/)
      end
    end
  end
end