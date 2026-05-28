class RemoveStatusInMarkEbookCompletion < ActiveRecord::Migration[6.0]
  def change
    remove_column :mark_ebook_completions, :status, :boolean
  end
end
