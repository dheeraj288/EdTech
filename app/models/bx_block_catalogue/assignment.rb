require 'searchkick'
module BxBlockCatalogue
  class Assignment < BxBlockCatalogue::ApplicationRecord
    self.table_name = :assignments
    include Searchkick
    
    has_one_attached :assignment
    has_one_attached :thumbnail
    belongs_to :subject_management, class_name: "BxBlockCatalogue::SubjectManagement", optional: true
    belongs_to :class_division, class_name: "BxBlockCategories::ClassDivision", optional: true
	
	has_many :student_assignments, class_name: 'BxBlockCatalogue::StudentAssignment', dependent: :destroy
    has_many :accounts, class_name: "AccountBlock::Account", through: :student_assignments	
	
	validates_presence_of :title, :description, :assignment
	# validates :description, length: { maximum: 20 }
	validate :assignment_file_format

		validates :thumbnail, presence: :true

	  private

	  def assignment_file_format
	    return unless assignment.attached?

	    unless assignment.blob.content_type.in?(%w[application/pdf application/msword application/vnd.openxmlformats-officedocument.wordprocessingml.document])
	      errors.add(:assignment, 'must be a PDF or DOC file')
	    end
	  end
  end
end
