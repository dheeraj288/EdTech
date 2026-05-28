class AddDownloadedDateToAssignmentDownloads < ActiveRecord::Migration[6.0]
  def change
  	add_column :assignment_downloads, :downloaded_date, :date
  	add_column :assignment_downloads, :mark_as_complete_ebook, :boolean, default: false
  	
  end
end
