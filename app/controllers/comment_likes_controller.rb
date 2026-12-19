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

    respond_with_votes
  end

  def destroy
    reaction = @comment.comment_likes.find_by(user: current_user)

    if reaction
      authorize! :destroy, reaction
      reaction.destroy!
    end

    respond_with_votes
  end

  private

  def set_comment
    @post = Post.published.find(params[:post_id])
    @comment = @post.comments.find(params[:comment_id])
  end

  def respond_with_votes
    return_params = params.permit(
      :from,
      :q,
      :category,
      :open_post
    ).to_h

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          helpers.dom_id(@comment, :votes),
          partial: "comments/votes",
          locals: {
            comment: @comment,
            return_params: return_params
          }
        )
      end

      format.html do
        redirect_to media_return_path(@post, open_comments: true),
          status: :see_other
      end
    end
  end
end