class CommentLikesController < ApplicationController
  include MediaNavigation

  before_action :authenticate_user!
  before_action :set_comment

  def create
    value = params[:value].to_s

    unless %w[1 -1].include?(value)
      return redirect_to media_return_path(@post, open_comments: true),
        alert: "Неизвестная реакция",
        status: :see_other
    end

    reaction = @comment.comment_likes.find_or_create_by!(user: current_user) do |record|
      record.value = value.to_i

      authorize! :create, record
    end

    authorize! :update, reaction

    reaction.update!(value: value.to_i)

    redirect_to media_return_path(@post, open_comments: true),
      status: :see_other
  end

  def destroy
    reaction = @comment.comment_likes.find_by(user: current_user)

    if reaction
      authorize! :destroy, reaction

      reaction.destroy!
    end

    redirect_to media_return_path(@post, open_comments: true),
      status: :see_other
  end

  private

  def set_comment
    @post = Post.published.find(params[:post_id])
    @comment = @post.comments.find(params[:comment_id])
  end
end