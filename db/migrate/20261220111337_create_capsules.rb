class CreateCapsules < ActiveRecord::Migration[8.1]
  def change
    create_table :capsules do |t|
      t.string :title
      t.text :body
      t.date :unlock_on

      t.timestamps
    end
  end
end
