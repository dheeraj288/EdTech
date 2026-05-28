class AddPublishedToBundleManagement < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_bulk_uploading_bundles, :published, :boolean, default: false
  end
end
