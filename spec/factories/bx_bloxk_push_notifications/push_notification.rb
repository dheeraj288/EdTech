FactoryBot.define do
  factory :push_notification, class: 'BxBlockPushNotifications::PushNotification' do
    account
    push_notificable { create(:account) }
    remarks { "Sample notification message" }
    is_read { false }
    notify_type { "sample_notification_type" }
  end
end