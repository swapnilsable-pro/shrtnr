class CreateShortUrls < ActiveRecord::Migration[8.1]
  def change
    create_table :short_urls do |t|
      t.text :original_url, null: false
      t.string :short_code, null: false, limit: 32
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :short_urls, :short_code, unique: true
    add_index :short_urls, :original_url, unique: true, where: "active", name: "index_short_urls_on_active_original_url"
  end
end
