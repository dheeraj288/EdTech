class CreateTax < ActiveRecord::Migration[6.0]
  def change
    create_table :taxes do |t|
      t.string :tax
    end
  end
end
