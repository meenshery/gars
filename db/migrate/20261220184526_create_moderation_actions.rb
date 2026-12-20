class CreateModerationActions < ActiveRecord::Migration[8.1]
  def change
    create_table :moderation_actions do |t|
      t.references :moderator,
        null: false,
        foreign_key: { to_table: :users }

      t.bigint :post_id, null: false
      t.string :reason, null: false
      t.text :comment, null: false, default: ""

      t.timestamps
    end

    add_index :moderation_actions, :post_id
  end
end