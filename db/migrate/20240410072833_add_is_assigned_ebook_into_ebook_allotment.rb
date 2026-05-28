class AddIsAssignedEbookIntoEbookAllotment < ActiveRecord::Migration[6.0]
  def change
    add_column :ebook_allotments, :is_assigned_ebook, :boolean, default: false
  end
end
