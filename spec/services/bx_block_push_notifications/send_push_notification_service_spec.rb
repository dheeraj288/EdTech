require 'rails_helper'

RSpec.describe BxBlockPushNotifications::SendPushNotification do
  describe '#call' do
    let(:title) { "Test Title" }
    let(:message) { "Test Message" }
    let(:user_ids) { [1, 2, 3] }
    let(:app_url) { "https://example.com" }
    let(:service) { described_class.new(title: title, message: message, user_ids: user_ids, app_url: app_url) }
    context 'when the provider sends a notification successfully' do
      before do
        allow(BxBlockPushNotifications::Provider).to receive(:send_push_notification).and_return(true)
      end

      it 'calls the Provider to send the push notification' do
        expect(BxBlockPushNotifications::Provider).to receive(:send_push_notification)
          .with(title: title, message: message, user_ids: user_ids, app_url: app_url)

        service.call
      end
    end

    context 'when an error occurs while sending the notification' do
      before do
        allow(BxBlockPushNotifications::Provider).to receive(:send_push_notification).and_raise("Notification error")
      end

      it 'raises an error' do
        expect {
          service.call
        }.to raise_error("Notification error")
      end
    end
  end
end