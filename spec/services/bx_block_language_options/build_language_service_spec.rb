require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::BuildLanguages, type: :service do
  describe '.call' do
    it 'creates languages if they do not exist' do
      expect {
        BxBlockLanguageOptions::BuildLanguages.call
      }.to change(BxBlockLanguageOptions::Language, :count).by(8)
    end

    it 'does not create duplicates if languages already exist' do
      BxBlockLanguageOptions::BuildLanguages.call

      expect {
        BxBlockLanguageOptions::BuildLanguages.call
      }.not_to change(BxBlockLanguageOptions::Language, :count)
    end

    it 'creates language records with the correct name and language_code' do
      BxBlockLanguageOptions::BuildLanguages.call

      language = BxBlockLanguageOptions::Language.find_by(name: "Hindi")
      expect(language).to be_present
      expect(language.language_code).to eq("hi")
    end
  end
end