require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::CreateAndUpdateTranslations, type: :service do
  describe '.call' do
    let(:translations) do
      {
        "en" => {
          "greetings" => {
            "hello" => "Hello",
            "goodbye" => "Goodbye"
          },
          "errors" => {
            "not_found" => "Not Found"
          }
        }
      }
    end
    before do
      allow(YAML).to receive(:load_file).and_return(translations)
    end

    it 'creates application messages for each translation if not already present' do
      expect {
        BxBlockLanguageOptions::CreateAndUpdateTranslations.call
      }.to change(BxBlockLanguageOptions::ApplicationMessage, :count).by(3)

      expect(BxBlockLanguageOptions::ApplicationMessage.find_by(name: 'greetings.hello')).to be_present

      expect(BxBlockLanguageOptions::ApplicationMessage.find_by(name: 'greetings.goodbye')).to be_present
      expect(BxBlockLanguageOptions::ApplicationMessage.find_by(name: 'errors.not_found')).to be_present
    end

    it 'does not create duplicate application messages' do
      BxBlockLanguageOptions::CreateAndUpdateTranslations.call

      expect {
        BxBlockLanguageOptions::CreateAndUpdateTranslations.call
      }.not_to change(BxBlockLanguageOptions::ApplicationMessage, :count)
    end
  end

  describe 'private methods' do
    describe '.flatten_hash' do
      it 'flattens nested hashes correctly' do
        nested_hash = {
          "greetings" => { "hello" => "Hello", "goodbye" => "Goodbye" },
          "errors" => { "not_found" => "not found" }
        }
        expected_flattened = {
          "greetings.hello" => "Hello",
          "greetings.goodbye" => "Goodbye",
          "errors.not_found" => "not found"
        }
        result = described_class.send(:flatten_hash, nested_hash)
        expect(result).to eq(expected_flattened)
      end
    end
  end
end