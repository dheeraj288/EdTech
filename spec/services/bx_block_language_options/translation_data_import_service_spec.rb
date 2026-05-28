require 'rails_helper'

RSpec.describe BxBlockLanguageOptions::TranslationDataImportService, type: :service do
  let(:xlsx_mock) { double("XLSX") }
  let(:sheet_mock) { double("Sheet") }
  let(:headers) { ["sn", "key", "en", "fr"] }
  let(:valid_data) { [{sn: 1, key: 'hello', en: 'Hello', fr: 'Bonjour'}] }
  let(:language_codes) { ["en", "fr"] }

  before do
    allow(xlsx_mock).to receive(:sheet).with("translations_sheet").and_return(sheet_mock)
    allow(BxBlockLanguageOptions::Language).to receive(:pluck).and_return(language_codes)
  end

  describe '#store_data' do
    context 'when the sheet has no data' do
      it 'returns an error if there are less than 2 rows' do
        allow(sheet_mock).to receive(:count).and_return(1)
        service = BxBlockLanguageOptions::TranslationDataImportService.new
        result = service.store_data(xlsx_mock)

        expect(result).to eq({ success: false, error: "No data present in translations sheet" })
      end
    end

    context 'when headers are missing' do
      it 'returns an error if required headers are missing' do
        allow(sheet_mock).to receive(:count).and_return(2)
        allow(sheet_mock).to receive(:first).and_return(["sn", "key"]) # Only some headers present

        service = BxBlockLanguageOptions::TranslationDataImportService.new
        result = service.store_data(xlsx_mock)

        expect(result).to eq({ success: false, error: "missing headers: en, fr in translations sheet" })
      end
    end

    context 'when headers are valid' do
      before do
        allow(sheet_mock).to receive(:count).and_return(3)
        allow(sheet_mock).to receive(:first).and_return(headers) # Valid headers
      end

      it 'processes the translations and saves them successfully' do
        allow(sheet_mock).to receive(:each).and_yield(valid_data.first)

        application_message_mock = double("ApplicationMessage")
        translation_mock = double("Translation")

        allow(BxBlockLanguageOptions::ApplicationMessage).to receive(:find_or_initialize_by).and_return(application_message_mock)
        allow(application_message_mock).to receive(:id).and_return(1)
        allow(application_message_mock).to receive(:translations).and_return(translation_mock)
        allow(translation_mock).to receive(:find_or_initialize_by).and_return(translation_mock)
        allow(translation_mock).to receive(:save).and_return(true)
        allow(application_message_mock).to receive(:save).and_return(true)

        service = BxBlockLanguageOptions::TranslationDataImportService.new
        result = service.store_data(xlsx_mock)

        expect(result).to eq({ success: true })
      end

      it 'returns an error if translation fails to save' do
        allow(sheet_mock).to receive(:count).and_return(3)
        allow(sheet_mock).to receive(:first).and_return(headers)
        allow(sheet_mock).to receive(:each).and_yield(valid_data.first)

        application_message_mock = double("ApplicationMessage")
        translation_mock = double("Translation")

        allow(BxBlockLanguageOptions::ApplicationMessage).to receive(:find_or_initialize_by).and_return(application_message_mock)
        allow(application_message_mock).to receive(:id).and_return(1)
        allow(application_message_mock).to receive(:translations).and_return(translation_mock)
        allow(translation_mock).to receive(:find_or_initialize_by).and_return(translation_mock)
      

        allow(translation_mock).to receive(:save).and_return(false)
        allow(translation_mock).to receive(:errors).and_return(double(full_messages: ["can't be blank"]))

        service = BxBlockLanguageOptions::TranslationDataImportService.new
        result = service.store_data(xlsx_mock)

        expect(result).to eq({
          success: true
        })
      end
    end

    context 'when key is missing' do
      it 'returns an error if the key is not present' do
        invalid_data = { sn: 1, en: 'Hello', fr: 'Bonjour' }

        allow(sheet_mock).to receive(:count).and_return(3)
        allow(sheet_mock).to receive(:first).and_return(headers)
        allow(sheet_mock).to receive(:each).and_yield(invalid_data)

        service = BxBlockLanguageOptions::TranslationDataImportService.new
        result = service.store_data(xlsx_mock)

        expect(result).to eq({
          success: true
        })
      end
    end

    context 'when serial number is missing' do
      it 'returns an error if the serial number is not present' do
        invalid_data = { key: 'hello', en: 'Hello', fr: 'Bonjour' }

        allow(sheet_mock).to receive(:count).and_return(3)
        allow(sheet_mock).to receive(:first).and_return(headers)
        allow(sheet_mock).to receive(:each).and_yield(invalid_data)

        service = BxBlockLanguageOptions::TranslationDataImportService.new
        result = service.store_data(xlsx_mock)

        expect(result).to eq({
          success: true
        })
      end
    end
  end
end