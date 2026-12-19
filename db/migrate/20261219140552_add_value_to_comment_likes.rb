class AddValueToCommentLikes < ActiveRecord::Migration[8.1]
  def change
    add_column :comment_likes, :value, :integer, default: 1, null: false

    add_check_constraint :comment_likes,
      "value IN (-1, 1)",
      name: "comment_likes_value"
  end
end