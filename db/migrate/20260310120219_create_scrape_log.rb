class CreateScrapeLog < ActiveRecord::Migration[8.1]
  def change
    create_table :scrape_logs do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :job_type
      t.string :status
      t.integer :items_found
      t.integer :items_created
      t.integer :items_updated
      t.text :error_message
      t.datetime :started_at
      t.datetime :finished_at

      t.timestamps
    end
  end
end
