class PostsController < ApplicationController
  include MediaNavigation

  before_action :authenticate_user!, except: %i[index show]
  before_action :set_post, only: %i[show edit update destroy]

  def index
    load_feed

    @composer_post = current_user.posts.build if user_signed_in?
  end

  def show
    authorize! :read, @post

    @comments = @post.comments
      .with_attached_image
      .includes(:comment_likes, user: { avatar_image_attachment: :blob })
      .order(:created_at, :id)

    @comment = Comment.new
  end

  def new
    @post = current_user.posts.build

    authorize! :create, @post

    load_feed
  end

  def create
    @post = current_user.posts.build

    authorize! :create, @post

    assign_post_attributes

    if @post.save
      if @post.scheduled?
        redirect_to profile_path,
          notice: "Пост запланирован",
          status: :see_other
      else
        redirect_to posts_path(anchor: "post_#{@post.id}"),
          notice: "Пост опубликован",
          status: :see_other
      end
    else
      load_feed

      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize! :update, @post

    load_feed
  end

  def update
    authorize! :update, @post

    assign_post_attributes

    if @post.save
      destination = @post.scheduled? ? profile_path : post_path(@post)

      redirect_to destination,
        notice: "Пост сохранён",
        status: :see_other
    else
      load_feed

      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize! :destroy, @post

    @post.destroy!

    redirect_to posts_path(media_feed_filters.except(:open_post)),
      notice: "Пост удалён",
      status: :see_other
  end

  private

  def load_feed
    filters = media_feed_filters

    @query = filters[:q].to_s.strip
    @category = filters[:category] if Post::CATEGORIES.include?(filters[:category])
    @open_post_id = filters[:open_post].to_s

    @posts = Post.published
      .with_attached_cover
      .with_attached_images
      .includes(:post_reactions, user: { avatar_image_attachment: :blob })
      .order(published_at: :desc, id: :desc)

    if @category.present?
      @posts = @posts.where(category: @category)
    end

    if @query.present?
      query = @query.downcase

      @posts = @posts.select do |post|
        post.body.to_s.downcase.include?(query) ||
          post.title.to_s.downcase.include?(query)
      end
    end

    @posts = @posts.to_a

    @comment_counts = Comment
      .where(post_id: @posts.map(&:id))
      .group(:post_id)
      .count
  end

  def set_post
    @post = Post.with_attached_cover
      .with_attached_images
      .includes(:post_reactions, user: { avatar_image_attachment: :blob })
      .find(params[:id])
  end

  def post_params
    params.expect(post: [:body, :category, :scheduled_at, images: [], remove_image_ids: []])
  end

  def assign_post_attributes
    attributes = post_params

    @post.assign_attributes(attributes.slice(:body, :category))
    @post.status = "published"
    @post.scheduled_at = attributes[:scheduled_at].to_s

    uploads = Array(attributes[:images]).grep(ActionDispatch::Http::UploadedFile)
    remove_ids = Array(attributes[:remove_image_ids]).map(&:to_s)

    return if uploads.empty? && remove_ids.empty?

    retained = @post.images.attachments.reject do |attachment|
      remove_ids.include?(attachment.id.to_s)
    end

    @post.images = retained.map(&:blob) + uploads
  end
end