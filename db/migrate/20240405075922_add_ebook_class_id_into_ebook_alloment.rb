class AddEbookClassIdIntoEbookAlloment < ActiveRecord::Migration[6.0]
  def change
  	add_column :ebook_allotments, :ebook_class_id, :integer
  end
end
