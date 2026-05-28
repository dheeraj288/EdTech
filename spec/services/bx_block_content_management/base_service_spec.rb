require 'rails_helper'

class DummyClass
	include BxBlockContentManagement::Base

	def import_data
	end

	def get_headers
		{ 0 => 'Header1', 1 => 'Header2' }
	end
end

RSpec.describe BxBlockContentManagement::Base do
  let(:xlsx_mock) { instance_double("Xlsx") }
  let(:sheet_name) { "Sheet1" }
  let(:error_tracker) { instance_double("ErrorTracker", add_errors: nil) }
  let(:sheet_content) { [['Header1', 'Header2'], ['Row1Data1', 'Row1Data2'], ['Row2Data1', 'Row2Data2']] }

  before do
    allow(xlsx_mock).to receive(:sheets).and_return([sheet_name])
    allow(xlsx_mock).to receive(:sheet).with(sheet_name).and_return(sheet_content)
  end

  subject { DummyClass.new }

  describe "#call" do
it "processes the sheet if the headers are valid" do
  allow(subject).to receive(:import_data).and_return(nil)
  allow(subject).to receive(:verify_headers?).and_return(true)

  allow(subject).to receive(:process_sheet_content).and_wrap_original do |m, sheet|
   sheet.drop(1).each do |row|
   	subject.instance_variable_get(:@sheet_content) << row
   end
  end
  subject.call(xlsx_mock, sheet_name, error_tracker)

  expect(subject.instance_variable_get(:@sheet_content)).to eq([["Row1Data1", "Row1Data2"], ["Row2Data1", "Row2Data2"]])
end

it "raises an error if the headers are missing" do
  allow(subject).to receive(:verify_headers?).and_return(false)
  allow(subject).to receive(:get_missing_header_message).and_return("Missing headers!")

  expect(error_tracker).to receive(:add_errors).with("Missing headers!")
    subject.call(xlsx_mock, sheet_name, error_tracker)
end

  end

  describe "#validate_headers!" do
    it "raises an InvalidSheetHeaders error if headers are invalid" do
      allow(subject).to receive(:verify_headers?).and_return(false)
      allow(subject).to receive(:get_missing_header_message).and_return("Missing headers!")
  expect {
    subject.validate_headers!
  }.to raise_error(BxBlockContentManagement::InvalidSheetHeaders, "Missing headers!")
end

  end

  describe "#build_attributes" do
    it "strips and builds attributes from the row" do
      row = { 0 => ' Value1 ', 1 => 'Value2' }
      headers = { 0 => 'header1', 1 => 'header2' }
      allow(subject).to receive(:get_headers).and_return(headers)
  result = subject.build_attributes(row)
  expect(result).to eq({0=>"Value1", 1=>"Value2"})
end

  end
end