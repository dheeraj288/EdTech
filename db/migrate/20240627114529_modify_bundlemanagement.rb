class ModifyBundlemanagement < ActiveRecord::Migration[6.0]
  def change
    remove_column :bx_block_bulk_uploading_bundles, :immediate_download, :boolean
    remove_column :bx_block_bulk_uploading_bundles, :lifetime_access, :boolean
    add_column :bx_block_bulk_uploading_bundles, :tag, :string
  end
end
