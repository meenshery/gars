class CommentsController < ApplicationController
  include MediaNavigation

  before_action :authenticate_user!, except: :index
  before_action :set_post

  def index
    @comments = comments_scope
    @comment = Comment.new
  end

  def create
    @comment = @post.comments.build(comment_params)
    @comment.user = current_user

    authorize! :create, @comment

    if @comment.save
      redirect_to media_return_path(@post, open_comments: true),
        status: :see_other
    else
      @comments = comments_scope

      render "posts/show", status: :unprocessable_entity
    end
  end

  def destroy
    @comment = @post.comments.find(params[:id])

    authorize! :destroy, @comment

    @comment.destroy!

    redirect_to media_return_path(@post, open_comments: true),
      status: :see_other
  end

  private

  def set_post
    @post = Post.published.find(params[:post_id])
  end

  def comments_scope
    @post.comments
      .with_attached_image
      .includes(:comment_likes, user: { avatar_image_attachment: :blob })
      .order(:created_at, :id)
  end

  def comment_params
    params.expect(comment: [:body, :image])
  end
end