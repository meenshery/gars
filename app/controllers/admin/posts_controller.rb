module Admin
  class PostsController < BaseController
    before_action :set_post, only: %i[edit destroy]

    def index
      authorize! :read, Post

      @categories = Post::CATEGORIES
      @authors = User.joins(:posts).distinct.order(:username)

      @posts = Post.with_attached_cover
        .with_attached_images
        .includes(:user)
        .order(created_at: :desc)

      filter_by_category
      filter_by_status
      filter_by_author
      filter_by_search
    end

    def new
      authorize! :create, current_user.posts.build

      redirect_to new_post_path
    end

    def edit
      authorize! :update, @post

      redirect_to edit_post_path(@post)
    end

    def destroy
      authorize! :destroy, @post

      destination = if params[:from] == "reports"
        admin_post_reports_path(
          query: params[:query].presence
        )
      else
        admin_posts_path(
          params.permit(
            :query,
            :category,
            :status,
            :author_id
          ).to_h.compact_blank
        )
      end

      comment = params[:moderation_comment].to_s.strip
      reason = params[:reason].to_s.presence || "other"

      action = ModerationAction.new(
        moderator: current_user,
        post_id: @post.id,
        reason: reason,
        comment: comment
      )

      unless action.valid?
        return redirect_to destination,
          alert: "Укажите корректную причину удаления",
          status: :see_other
      end

      @post.with_lock do
        action.save!
        @post.destroy!
      end

      redirect_to destination,
        notice: "Пост удалён",
        status: :see_other

    rescue ActiveRecord::RecordNotDestroyed,
           ActiveRecord::RecordInvalid,
           ActiveRecord::InvalidForeignKey

      redirect_to destination,
        alert: "Не удалось удалить пост",
        status: :see_other
    end

    private

    def filter_by_category
      return if params[:category].blank?

      @posts = @posts.where(
        category: params[:category]
      )
    end

    def filter_by_status
      case params[:status]
      when "scheduled"
        @posts = @posts.scheduled
      when "published"
        @posts = @posts.published
      end
    end

    def filter_by_author
      return if params[:author_id].blank?

      @posts = @posts.where(
        user_id: params[:author_id]
      )
    end

    def filter_by_search
      query = params[:query].to_s.strip.downcase

      return if query.blank?

      matching_ids = @posts
        .pluck(:id, :title, :body)
        .filter_map do |id, title, body|

        if title.to_s.downcase.include?(query) ||
           body.to_s.downcase.include?(query)
          id
        end
      end

      @posts = @posts.where(id: matching_ids)
    end

    def set_post
      @post = Post.find(params[:id])
    end
  end
end