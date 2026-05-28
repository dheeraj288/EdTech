class AddColumnsToBxBlockBulkUploadingBundles < ActiveRecord::Migration[6.0]
  def change
  	add_column :bx_block_bulk_uploading_bundles, :immediate_download, :boolean, default: false
  	add_column :bx_block_bulk_uploading_bundles, :lifetime_access, :boolean, default: false
  end
end
