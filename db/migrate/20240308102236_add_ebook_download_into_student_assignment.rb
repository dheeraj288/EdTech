class AddEbookDownloadIntoStudentAssignment < ActiveRecord::Migration[6.0]
  def change
  	add_column :assignment_downloads, :ebook_download, :boolean, default: false
  	add_column :assignment_downloads, :ebook_id, :integer
  end
end
