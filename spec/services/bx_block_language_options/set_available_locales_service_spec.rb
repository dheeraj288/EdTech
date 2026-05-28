require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::SetAvailableLocales, type: :service do
  describe '.call' do
    before do
      allow(I18n).to receive(:default_locale).and_return(:en)
    end

    context 'when the Language table exists' do
      it 'sets available locales to the default locale and the language codes from the database' do
        allow(BxBlockLanguageOptions::Language).to receive(:table_exists?).and_return(true)
        allow(BxBlockLanguageOptions::Language).to receive(:pluck).with(:language_code).and_return(['es', 'fr'])

        described_class.call

        expect(I18n.available_locales).to match_array([:en, :es, :fr])
      end
    end

    context 'when the Language table does not exist' do
      it 'sets available locales to the default locale only' do
        allow(BxBlockLanguageOptions::Language).to receive(:table_exists?).and_return(false)

        described_class.call

        expect(I18n.available_locales).to match_array([:en])
      end
    end

    context 'when there is an exception in checking table existence' do
      it 'rescues the error and sets available locales to the default locale only' do
        allow(BxBlockLanguageOptions::Language).to receive(:table_exists?).and_raise(StandardError)

        described_class.call

        expect(I18n.available_locales).to match_array([:en])
      end
    end
  end
end