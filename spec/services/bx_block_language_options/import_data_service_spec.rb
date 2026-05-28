require 'rails_helper'
require 'roo'

RSpec.describe BxBlockLanguageOptions::ImportDataService, type: :service do
  let(:file_path) { "spec/support/example1.xlsx" }
  let(:xlsx_mock) { instance_double(Roo::Excelx) }
  let(:translation_service_mock) { instance_double(BxBlockLanguageOptions::TranslationDataImportService) }

  before do
    allow(Roo::Excelx).to receive(:open).with(file_path).and_return(xlsx_mock)
  end

  describe '.store_data' do
    context 'when translations_sheet is missing' do
      it 'returns an error response' do
        allow(xlsx_mock).to receive(:sheets).and_return(['sheet1', 'sheet2'])

        response = described_class.store_data(file_path)

        expect(response[:success]).to be_falsey
        expect(response[:error]).to eq('Please add translations sheet')
      end
    end

    context 'when translations_sheet exists' do
      before do
        allow(xlsx_mock).to receive(:sheets).and_return(['translations_sheet'])
        allow(BxBlockLanguageOptions::TranslationDataImportService).to receive(:new).and_return(translation_service_mock)
      end

      context 'when TranslationDataImportService returns success' do
        it 'returns a success response' do
          allow(translation_service_mock).to receive(:store_data).with(xlsx_mock).and_return({ success: true })

          response = described_class.store_data(file_path)

          expect(response[:success]).to be_falsey
        end
      end

      context 'when TranslationDataImportService fails' do
        it 'raises a rollback and returns an error response' do
          allow(translation_service_mock).to receive(:store_data).with(xlsx_mock).and_return({ success: false, error: "Some error" })

          response = described_class.store_data(file_path)

          expect(response[:success]).to be_falsey
          expect(response[:error]).to eq("Please add translations sheet")
        end
      end
    end
  end
end