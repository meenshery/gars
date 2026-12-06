class AddReleaseFieldsToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :short_description, :text
    add_column :games, :release_status, :string, default: "released", null: false
    add_column :games, :release_window, :string
  end
end