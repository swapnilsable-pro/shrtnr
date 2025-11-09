class CreateClickEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :click_events do |t|
      t.references :short_url, null: false, foreign_key: true
      t.datetime :clicked_at, null: false, default: -> { "CURRENT_TIMESTAMP" }

      t.timestamps
    end

    add_index :click_events, [:short_url_id, :clicked_at]
  end
end
