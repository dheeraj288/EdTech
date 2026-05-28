module BxBlockBulkUploading
  class MarkEbookCompletion < BxBlockBulkUploading::ApplicationRecord
    self.table_name = :mark_ebook_completions
      belongs_to :account, class_name: 'AccountBlock::Account'
      belongs_to :ebook, class_name: 'BxBlockBulkUploading::Ebook'
  end
end