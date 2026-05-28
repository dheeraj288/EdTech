require 'rails_helper'

RSpec.describe BxBlockCategories::ClassDivision, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:division_name) }
    it { should validate_presence_of(:account_id) }
    it { should validate_uniqueness_of(:account_id) }
  end

  describe 'associations' do
    it { should belong_to(:school_class).class_name('BxBlockCategories::SchoolClass').optional }
    it { should have_many(:accounts).class_name('AccountBlock::Account').dependent(:destroy) }
    it { should have_many(:subjects).class_name('BxBlockCatalogue::Subject') }
    it { should have_many(:subject_managements).class_name('BxBlockCatalogue::SubjectManagement').dependent(:destroy) }
    it { should have_many(:assignments).class_name('BxBlockCatalogue::Assignment').dependent(:destroy) }
    it { should have_many(:videos_lectures).class_name('BxBlockCatalogue::VideosLecture').dependent(:destroy) }
    it { should have_many(:ebook_allotments).class_name('BxBlockBulkUploading::EbookAllotment').dependent(:destroy) }
    it { should have_many(:bundle_managements).class_name('BxBlockBulkUploading::BundleManagement').dependent(:destroy) }
  end
end
