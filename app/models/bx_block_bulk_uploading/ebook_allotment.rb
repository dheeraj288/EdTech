module BxBlockBulkUploading
  class EbookAllotment < BxBlockBulkUploading::ApplicationRecord
    self.table_name = :ebook_allotments
    belongs_to :account, class_name: "AccountBlock::Account", dependent: :destroy
    belongs_to :ebook, class_name: "BxBlockBulkUploading::Ebook", dependent: :destroy
    belongs_to :student, class_name: "AccountBlock::Account", foreign_key: "student_id", dependent: :destroy
    belongs_to :class_division, class_name: "BxBlockCategories::ClassDivision", optional: true
    
  end
end
