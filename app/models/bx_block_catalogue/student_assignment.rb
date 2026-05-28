module BxBlockCatalogue
    class StudentAssignment < BxBlockCatalogue::ApplicationRecord
      self.table_name = :assignment_downloads
      belongs_to :assignment, class_name: 'BxBlockCatalogue::Assignment', optional: true
      belongs_to :account, class_name: 'AccountBlock::Account'
      belongs_to :ebook, class_name: 'BxBlockBulkUploading::Ebook', optional: true
    end
  end
  