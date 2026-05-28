class CreateStudentAssignmet < ActiveRecord::Migration[6.0]
  def change
    create_table :student_assignmets do |t|
      t.belongs_to :account
      t.belongs_to :assignments
      t.boolean :status, default: false
      t.boolean :download, default: false
    end
  end
end
