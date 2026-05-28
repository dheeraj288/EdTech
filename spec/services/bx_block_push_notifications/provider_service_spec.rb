require 'rails_helper'

RSpec.describe BxBlockPushNotifications::Provider do
  describe '.send_push_notification' do
    let(:title) { "Test Title" }
    let(:message) { "Test Message" }
    let(:user_ids) { [1, 2, 3] }
    let(:app_url) { "https://example.com" }
    let(:provider) { BxBlockPushNotifications::Provider::ONE_SIGNAL }
    before do
      allow(Rails.configuration.x.push_notifications).to receive(:provider).and_return(provider)
    end

    context 'when the provider is OneSignal' do
      it 'delegates the notification to the OneSignal provider' do
        expect(BxBlockPushNotifications::Providers::OneSignal).to receive(:send_push_notification)
          .with(title: title, message: message, user_ids: user_ids, app_url: app_url)

        BxBlockPushNotifications::Provider.send_push_notification(
          title: title,
          message: message,
          user_ids: user_ids,
          app_url: app_url
        )
      end
    end

    context 'when the provider is unsupported' do
      let(:unsupported_provider) { :unsupported_provider }

      before do
        allow(Rails.configuration.x.push_notifications).to receive(:provider).and_return(unsupported_provider)
      end

      it 'raises an error for unsupported provider' do
        expect {
          BxBlockPushNotifications::Provider.send_push_notification(
            title: title,
            message: message,
            user_ids: user_ids,
            app_url: app_url
          )
        }.to raise_error(RuntimeError, "Unsupported Push Notifications provider: #{unsupported_provider}. Supported: one_signal.")
      end
    end

    context 'when no provider is specified' do
      before do
        allow(Rails.configuration.x.push_notifications).to receive(:provider).and_return(nil)
      end

      it 'raises an error indicating a provider must be specified' do
        expect {
          BxBlockPushNotifications::Provider.send_push_notification(
            title: title,
            message: message,
            user_ids: user_ids,
            app_url: app_url
          )
        }.to raise_error(RuntimeError, "You must specify a Push Notifications provider. Supported: one_signal.")
      end
    end
  end
end