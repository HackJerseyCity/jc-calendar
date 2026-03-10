class CreateAgendaItems < ActiveRecord::Migration[8.1]
  def change
    create_table :agenda_items do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :title
      t.string :document_url
      t.date :published_on
      t.string :category

      t.timestamps
    end
    add_index :agenda_items, [:agency_id, :title, :published_on], unique: true, name: "idx_agenda_items_uniqueness"
  end
end
