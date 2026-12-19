class CommentLikesController < ApplicationController
  include MediaNavigation

  before_action :authenticate_user!
  before_action :set_comment

  def create
    @comment.comment_likes.find_or_create_by!(user: current_user) do |like|
      authorize! :create, like
    end

    redirect_to media_return_path(@post, open_comments: true), status: :see_other
  end

  def destroy
    like = @comment.comment_likes.find_by(user: current_user)

    if like
      authorize! :destroy, like
      like.destroy!
    end

    redirect_to media_return_path(@post, open_comments: true), status: :see_other
  end

  private

  def set_comment
    @post = Post.published.find(params[:post_id])
    @comment = @post.comments.find(params[:comment_id])
  end
end