require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::Language, type: :model do
  subject {
    described_class.new(
      name: "English",
      language_code: "en",
      is_content_language: true,
      is_app_language: true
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

    it 'is invalid without a language_code' do
      subject.language_code = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:language_code]).to include("can't be blank")
    end

    it 'is invalid with a duplicate name (case insensitive)' do
      described_class.create!(name: "English", language_code: "en")
      duplicate_language = described_class.new(name: "english", language_code: "en")
      expect(duplicate_language).not_to be_valid
      expect(duplicate_language.errors[:name]).to include("has already been taken")
    end

    it 'is invalid with a duplicate language_code (case insensitive)' do
      described_class.create!(name: "French", language_code: "fr")
      duplicate_language = described_class.new(name: "German", language_code: "FR")
      expect(duplicate_language).not_to be_valid
      expect(duplicate_language.errors[:language_code]).to include("has already been taken")
    end
  end

  describe 'scopes' do
    let!(:content_language) { described_class.create!(name: "English", language_code: "en", is_content_language: true) }
    let!(:app_language) { described_class.create!(name: "French", language_code: "fr", is_app_language: true) }

    it 'returns content languages' do
      expect(described_class.content_languages).to include(content_language)
      expect(described_class.content_languages).not_to include(app_language)
    end

    it 'returns app languages' do
      expect(described_class.app_languages).to include(app_language)
      expect(described_class.app_languages).not_to include(content_language)
    end
  end

  describe 'callbacks' do
    it 'triggers update_available_locales after commit' do
      expect(subject).to receive(:update_available_locales)
      subject.save!
    end
  end
end
