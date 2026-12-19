class AddValueToCommentLikes < ActiveRecord::Migration[8.1]
  def change
    add_column :comment_likes, :value, :integer
  end
end
