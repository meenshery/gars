class CreatePostReports < ActiveRecord::Migration[8.1]
  def change
    create_table :post_reports do |t|
      t.references :post, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :reason
      t.datetime :resolved_at

      t.timestamps
    end

    add_index :post_reports, [:post_id, :user_id], unique: true
  end
end