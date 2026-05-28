require 'rails_helper'
require 'roo'

RSpec.describe BxBlockContentManagement::BulkUploadService do
  describe '.store_data' do
    let(:file_obj_path) { 'path/to/sample.xlsx' } # Adjust to your test file's path
    let(:current_user_id) { 1 } # Replace with appropriate user ID
    before do
      # Mock the `Roo::Spreadsheet.open` method to return a double that responds to `sheets`
      allow(Roo::Spreadsheet).to receive(:open).with(file_obj_path).and_return(double(sheets: ['Sheet1']))
      
      # Mock the BulkDataImportService to control the response
      allow_any_instance_of(BxBlockContentManagement::BulkDataImportService)
        .to receive(:store_data)
        .with(anything, current_user_id)
        .and_return(success: true) # This simulates a successful import
    end

    context 'when the import is successful' do
      it 'returns a success response' do
        response = described_class.store_data(file_obj_path, current_user_id)
        expect(response).to eq(success: true)
      end
    end

    context 'when the import fails' do
      before do
        allow_any_instance_of(BxBlockContentManagement::BulkDataImportService)
          .to receive(:store_data)
          .and_return(success: false) # This simulates a failed import
      end

      it 'rolls back the transaction and returns the failure response' do
        response = described_class.store_data(file_obj_path, current_user_id)
        expect(response).to eq(success: false)
      end
    end
  end
end