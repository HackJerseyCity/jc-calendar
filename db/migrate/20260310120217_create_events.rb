class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :title
      t.text :description
      t.string :location
      t.datetime :starts_at
      t.datetime :ends_at
      t.string :source_url
      t.string :source_uid

      t.timestamps
    end
    add_index :events, [:agency_id, :source_uid], unique: true
  end
end
