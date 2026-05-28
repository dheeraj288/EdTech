class CreateAssignmentDownload < ActiveRecord::Migration[6.0]
  def change
    create_table :assignment_downloads do |t|
    	t.belongs_to :account
      t.belongs_to :assignment
      t.boolean :mark_as_complete, default: false
      t.boolean :assignment_download, default: false
    end
  end
end
