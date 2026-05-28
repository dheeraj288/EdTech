require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::SerializeTranslations do
  describe '.call' do
    let(:application_message1) { double('ApplicationMessage', name: 'welcome', message: 'Welcome to our app!') }
    let(:application_message2) { double('ApplicationMessage', name: 'goodbye', message: 'Goodbye!') }
    let(:application_messages) { double('ApplicationMessagesRelation') }

    it 'serializes application messages into a hash' do
      allow(application_messages).to receive(:find_each).and_yield(application_message1).and_yield(application_message2)

      result = described_class.call(application_messages)

      expect(result).to eq({
        'welcome' => 'Welcome to our app!',
        'goodbye' => 'Goodbye!'
      })
    end

    it 'returns an empty hash when there are no application messages' do
      allow(application_messages).to receive(:find_each)

      result = described_class.call(application_messages)

      expect(result).to eq({})
    end
  end
end