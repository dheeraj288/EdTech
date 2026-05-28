class AddPreviouslyDownloadedInRemoveBook < ActiveRecord::Migration[6.0]
  def change
    add_column :remove_books, :previously_downloaded_status, :boolean
  end
end
