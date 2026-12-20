class AddAvatarPresetToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :avatar_color, :string
    add_column :users, :avatar_character, :string
  end
end
