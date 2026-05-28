require 'rails_helper'

RSpec.describe BxBlockPushNotifications::PushNotification, type: :model do
  describe 'associations' do
    it { should belong_to(:push_notificable) }
    it { should belong_to(:account).class_name('AccountBlock::Account') }
  end

  describe 'validations' do
    it { should validate_presence_of(:remarks) }
  end
end
