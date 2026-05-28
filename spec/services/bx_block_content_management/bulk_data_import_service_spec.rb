require 'rails_helper'

RSpec.describe BxBlockContentManagement::BulkDataImportService do
  describe '#store_data' do
    let(:xlsx) { double('Xlsx File') }
    let(:current_user_id) { 1 }
    let(:error_tracker) { instance_double(BxBlockContentManagement::ErrorTracker) }
    
    subject { described_class.new }

    before do
      allow(BxBlockContentManagement::ErrorTracker).to receive(:new).and_return(error_tracker)
      allow(BxBlockContentManagement::CategoryImportService).to receive(:call)
      allow(BxBlockContentManagement::SubCategoryImportService).to receive(:call)
      allow(BxBlockContentManagement::ContentImportService).to receive(:call)
      allow(BxBlockContentManagement::PartnerImportService).to receive(:call)
    end

    context 'when there are no errors' do
      before do
        allow(error_tracker).to receive(:success?).and_return(true)
      end

      it 'calls the import services and returns success' do
        expect(BxBlockContentManagement::CategoryImportService).to receive(:call).with(xlsx, error_tracker)
        expect(BxBlockContentManagement::SubCategoryImportService).to receive(:call).with(xlsx, error_tracker)
        expect(BxBlockContentManagement::ContentImportService).to receive(:call).with(xlsx, error_tracker, current_user_id)
        expect(BxBlockContentManagement::PartnerImportService).to receive(:call).with(xlsx, error_tracker)

        result = subject.store_data(xlsx, current_user_id)

        expect(result).to eq({ success: true })
      end
    end

    context 'when there are errors' do
      before do
        allow(error_tracker).to receive(:success?).and_return(false)
        allow(error_tracker).to receive(:get_errors).and_return(['Error 1', 'Error 2'])
      end

      it 'calls the import services and returns failure with errors' do
        expect(BxBlockContentManagement::CategoryImportService).to receive(:call).with(xlsx, error_tracker)
        expect(BxBlockContentManagement::SubCategoryImportService).to receive(:call).with(xlsx, error_tracker)
        expect(BxBlockContentManagement::ContentImportService).to receive(:call).with(xlsx, error_tracker, current_user_id)
        expect(BxBlockContentManagement::PartnerImportService).to receive(:call).with(xlsx, error_tracker)

        result = subject.store_data(xlsx, current_user_id)

        expect(result).to eq({ success: false, errors: ['Error 1', 'Error 2'] })
      end
    end
  end
end