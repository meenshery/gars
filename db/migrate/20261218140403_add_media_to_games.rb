class AddMediaToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :screenshots, :json, default: [], null: false
    add_column :games, :video_filename, :string
  end
end