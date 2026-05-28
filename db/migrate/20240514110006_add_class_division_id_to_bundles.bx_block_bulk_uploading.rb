class AddClassDivisionIdToBundles < ActiveRecord::Migration[6.0]
  def change
    add_column :bx_block_bulk_uploading_bundles, :class_division_id, :bigint
    add_index :bx_block_bulk_uploading_bundles, :class_division_id
  end
end
