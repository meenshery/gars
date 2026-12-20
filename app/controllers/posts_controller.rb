class PostsController < ApplicationController
  include MediaNavigation
  include ProfileContent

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

    if profile_request?
      render_profile_editor
    else
      load_feed
    end
  end

  def create
    @post = current_user.posts.build

    authorize! :create, @post

    assign_post_attributes

    if @post.save
      if profile_request?
        message = @post.scheduled? ? "Пост запланирован" : "Пост опубликован"

        profile_redirect(
          message,
          close_editor: true
        )
      elsif @post.scheduled?
        flash[:profile_notice] = "Пост запланирован"

        redirect_to profile_path(section: "scheduled"),
          status: :see_other
      else
        redirect_to posts_path(anchor: "post_#{@post.id}"),
          notice: "Пост опубликован",
          status: :see_other
      end
    else
      if profile_request?
        render_profile_editor(status: :unprocessable_entity)
      else
        load_feed

        render :new, status: :unprocessable_entity
      end
    end
  end

  def edit
    authorize! :update, @post

    if profile_request?
      ensure_profile_owner!

      render_profile_editor
    else
      load_feed
    end
  end

  def update
    authorize! :update, @post

    ensure_profile_owner! if profile_request?

    assign_post_attributes

    if @post.save
      if profile_request?
        profile_redirect(
          "Пост сохранён",
          close_editor: true
        )
      elsif @post.scheduled?
        flash[:profile_notice] = "Пост сохранён"

        redirect_to profile_path(section: "scheduled"),
          status: :see_other
      else
        redirect_to post_path(@post),
          notice: "Пост сохранён",
          status: :see_other
      end
    else
      if profile_request?
        render_profile_editor(status: :unprocessable_entity)
      else
        load_feed

        render :edit, status: :unprocessable_entity
      end
    end
  end

  def destroy
    authorize! :destroy, @post

    ensure_profile_owner! if profile_request?

    @post.destroy!

    if profile_request?
      profile_redirect("Пост удалён")
    else
      redirect_to posts_path(media_feed_filters.except(:open_post)),
        notice: "Пост удалён",
        status: :see_other
    end
  end

  private

  def profile_request?
    params[:from] == "profile"
  end

  def ensure_profile_owner!
    unless @post.user_id == current_user.id
      raise CanCan::AccessDenied
    end
  end

  def render_profile_editor(status: :ok)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update(
          "profile_editor",
          partial: "application/profile_editor",
          locals: {
            post: @post,
            section: profile_section
          }
        ), status: status
      end

      format.html do
        load_profile_content

        @profile_editor_post = @post

        render "profiles/show", status: status
      end
    end
  end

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