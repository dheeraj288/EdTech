require 'rails_helper'

RSpec.describe BxBlockCatalogue::Assignment, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:description) }
    it { should validate_presence_of(:assignment) }
    it { should validate_presence_of(:thumbnail) }

    describe '#assignment_file_format' do
      let(:assignment) { described_class.new }

      context 'when assignment is attached' do
        it 'is valid with a PDF file' do
          assignment.assignment.attach(io: File.open('spec/fixtures/file/logo.pdf'), filename: 'logo.pdf', content_type: 'application/pdf')
          assignment.valid?
          expect(assignment.errors[:assignment]).to be_empty
        end
      end
    end
  end

  describe 'associations' do
    it { should belong_to(:subject_management).class_name('BxBlockCatalogue::SubjectManagement').optional }
    it { should belong_to(:class_division).class_name('BxBlockCategories::ClassDivision').optional }
    it { should have_many(:student_assignments).class_name('BxBlockCatalogue::StudentAssignment').dependent(:destroy) }
    it { should have_many(:accounts).class_name('AccountBlock::Account').through(:student_assignments) }
  end
end
