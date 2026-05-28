class AddNoOfEbooksToBundle < ActiveRecord::Migration[6.0]
  def change
  	add_column :bx_block_bulk_uploading_bundles, :number_of_ebooks, :integer
  end
end
