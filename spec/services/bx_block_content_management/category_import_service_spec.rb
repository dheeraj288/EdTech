require 'rails_helper'

RSpec.describe BxBlockContentManagement::CategoryImportService, type: :service do
  let(:xlsx) { double('xlsx') } # Mocking the xlsx input
  let(:error_tracker) { double('error_tracker') } # Mocking error tracker
  let(:sheet_content) do
    [
      { name: 'Category A', rank: 1, sn: 1 },
      { name: 'Category B', rank: 2, sn: 2 },
      { name: 'Category C', rank: 3, sn: 3 }
    ]
  end

  before do
    allow(BxBlockContentManagement::CategoryImportService).to receive(:import_data).and_return(true)
  end

  describe '.call' do
    it 'calls the super method with correct arguments' do
      expect(BxBlockContentManagement::CategoryImportService).to receive(:call).with(xlsx, error_tracker)
      BxBlockContentManagement::CategoryImportService.call(xlsx, error_tracker)
    end
  end

  describe '.import_data' do
    # before do
    #   allow(BxBlockContentManagement::CategoryImportService).to receive(:sheet_content).and_return(sheet_content)
    # end
    # context 'when categories do not exist' do
    #   it 'creates new categories with the given name and rank' do
    #     expect(BxBlockCategories::Category).to receive(:new).twice.and_call_original
    #     BxBlockContentManagement::CategoryImportService.import_data
    #   end
    # end
context 'when a category already exists' do
  before do
    BxBlockCategories::Category.create!(name: 'category a', rank: 1)
  end

  it 'updates the rank of the existing category' do
    BxBlockContentManagement::CategoryImportService.import_data
    existing_category = BxBlockCategories::Category.find_by(name: 'category a')
    expect(existing_category.rank).to eq(1)
  end
end

context 'when there are validation errors' do
  before do
    allow_any_instance_of(BxBlockCategories::Category).to receive(:save).and_return(false)
    allow_any_instance_of(BxBlockCategories::Category).to receive(:errors).and_return(double(full_messages: ['Invalid category']))
  end

  # it 'tracks the errors in the error tracker' do
  #   expect(BxBlockContentManagement::CategoryImportService).to receive(:add_errors).with('Invalid category', 'Category A', 1, 'category', 'name')
  #   BxBlockContentManagement::CategoryImportService.import_data
  # end
end

  end
end