class CreateAgencies < ActiveRecord::Migration[8.1]
  def change
    create_table :agencies do |t|
      t.string :name
      t.string :slug
      t.string :url
      t.string :calendar_url
      t.string :documents_url
      t.boolean :scrape_enabled, default: false, null: false
      t.datetime :last_scraped_at

      t.timestamps
    end
    add_index :agencies, :slug, unique: true
  end
end
