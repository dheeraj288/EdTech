class AddPublishIntoBxBlockBulkUploadingEbooks < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_bulk_uploading_ebooks, :published, :boolean, default: false
    add_column :bx_block_bulk_uploading_ebooks, :archived, :boolean, default: false
  end
end
