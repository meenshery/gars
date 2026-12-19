class CommentsController < ApplicationController
  include MediaNavigation

  before_action :authenticate_user!
  before_action :set_post

  def create
    @comment = @post.comments.build(comment_params)
    @comment.user = current_user

    authorize! :create, @comment

    if @comment.save
      redirect_to media_return_path(@post, open_comments: true), status: :see_other
    else
      @comments = @post.comments.includes(:user, :comment_likes).order(:created_at, :id)
      render "posts/show", status: :unprocessable_entity
    end
  end

  def destroy
    @comment = @post.comments.find(params[:id])

    authorize! :destroy, @comment
    @comment.destroy!

    redirect_to media_return_path(@post, open_comments: true), status: :see_other
  end

  private

  def set_post
    @post = Post.published.find(params[:post_id])
  end

  def comment_params
    params.expect(comment: [:body])
  end
end