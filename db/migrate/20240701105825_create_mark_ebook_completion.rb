class CreateMarkEbookCompletion < ActiveRecord::Migration[6.0]
  def change
    create_table :mark_ebook_completions do |t|
      t.belongs_to :account
      t.belongs_to :ebook
      t.boolean :status
    end
  end
end
