require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::ApplicationMessage, type: :model do
  subject {
    described_class.new(
      name: 'welcome_message',
      message: 'Welcome to the platform!'
    )
  }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    it 'is invalid without a name' do
      subject.name = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:name]).to include("can't be blank")
    end

    it 'is invalid with a duplicate name (case insensitive)' do
      described_class.create!(name: 'welcome_message', message: 'Hello!')
      duplicate_message = described_class.new(name: 'WELCOME_MESSAGE', message: 'Welcome!')
      expect(duplicate_message).not_to be_valid
      expect(duplicate_message.errors[:name]).to include('has already been taken')
    end

    context 'message translation' do
      let(:translation) { subject.translations.build(locale: :en, message: nil) }

      it 'is invalid without a message for EN locale' do
        translation.message = nil
        subject.save
        expect(translation.errors[:message]).to include("EN translation message can't be blank")
      end

      it 'is valid with a message for EN locale' do
        translation.message = 'Welcome to the platform!'
        expect(translation).to be_valid
      end
    end
  end

  describe '.translation_message' do
    it 'returns the message if translation exists' do
      subject.save!
      expect(described_class.translation_message('welcome_message')).to eq('Welcome to the platform!')
    end

    it 'returns a translation missing message if translation is absent' do
      expect(described_class.translation_message('nonexistent_key')).to eq('Translation not present for key: nonexistent_key')
    end
  end

  describe '.set_message_for' do
    it 'updates the message for an existing key' do
      subject.save!
      described_class.set_message_for('welcome_message', :en, 'New welcome message')
      expect(subject.reload.message).to eq('New welcome message')
    end

    it 'raises an error if the key does not exist' do
      expect {
        described_class.set_message_for('nonexistent_key', :en, 'Message for nonexistent key')
      }.to raise_error('Translation not present for key: nonexistent_key')
    end
  end
end