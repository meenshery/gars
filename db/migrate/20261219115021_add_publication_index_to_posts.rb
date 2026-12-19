class AddPublicationIndexToPosts < ActiveRecord::Migration[8.1]
  def change
    add_index :posts, [:status, :published_at]

    reversible do |dir|
      dir.up do
        execute <<~SQL
          UPDATE posts
          SET published_at = created_at
          WHERE status = 'published' AND published_at IS NULL
        SQL
      end
    end
  end
end