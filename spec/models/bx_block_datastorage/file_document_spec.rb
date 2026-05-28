require 'rails_helper'

RSpec.describe BxBlockDatastorage::FileDocument, type: :model do
  describe 'Associations' do
    it { should belong_to(:account).class_name('AccountBlock::Account') }
    it { should have_many_attached(:attachments) }
  end

  describe 'Validations' do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:description) }
  end

  describe 'Enums' do
    it { should define_enum_for(:document_type).with_values(['document', 'certificate', 'achievement']) }
  end

  describe '#document_file_url' do
    let(:attachment) { fixture_file_upload(Rails.root.join('spec/fixtures/files/sample.pdf'), 'application/pdf') }
  end

  describe 'Database Columns' do
    it { should have_db_column(:title).of_type(:string) }
    it { should have_db_column(:description).of_type(:text) }
  end
end
