class CreatePostReactions < ActiveRecord::Migration[8.1]
  def change
    create_table :post_reactions do |t|
      t.references :post, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :value, null: false

      t.timestamps
    end

    add_index :post_reactions, [:post_id, :user_id], unique: true

    add_check_constraint :post_reactions,
                         "value IN (-1, 1)",
                         name: "post_reactions_value"
  end
end