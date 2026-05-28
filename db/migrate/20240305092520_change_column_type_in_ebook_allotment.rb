class ChangeColumnTypeInEbookAllotment < ActiveRecord::Migration[6.0]
  def up
    change_column :ebook_allotments, :status, :boolean, using: 'status::boolean', default: false
  end

  def down
    change_column :ebook_allotments, :status, :string
  end
end
