class AddDeactivatedAtToShortUrls < ActiveRecord::Migration[8.1]
  def change
    add_column :short_urls, :deactivated_at, :datetime
  end
end
