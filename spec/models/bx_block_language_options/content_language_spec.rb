require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::ContentLanguage, type: :model do
  subject {
    described_class.new(
      account: AccountBlock::Account.new,
      language: BxBlockLanguageOptions::Language.new
    )
  }

  describe 'associations' do
    it 'belongs to account' do
      expect(subject).to belong_to(:account).class_name('AccountBlock::Account')
    end

    it 'belongs to language' do
      expect(subject).to belong_to(:language).class_name('BxBlockLanguageOptions::Language')
    end
  end

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(subject).to be_valid
    end

    it 'is invalid without an account' do
      subject.account = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:account]).to include('must exist')
    end

    it 'is invalid without a language' do
      subject.language = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:language]).to include('must exist')
    end
  end
end
