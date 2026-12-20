module ProfileContent
  extend ActiveSupport::Concern

  PROFILE_SECTIONS = %w[favorites posts scheduled].freeze

  private

  def profile_section
    section = params[:section].to_s

    PROFILE_SECTIONS.include?(section) ? section : "favorites"
  end

  def load_profile_content
    @section = profile_section
    @saved_collection = current_user.saved_collection

    case @section
    when "favorites"
      @favorite_games = @saved_collection.games.order(:title)
    when "posts"
      @posts = current_user.posts
        .where(status: "published")
        .where.not(published_at: nil)
        .with_attached_cover
        .with_attached_images
        .order(published_at: :desc, id: :desc)
    when "scheduled"
      @posts = current_user.posts
        .scheduled
        .with_attached_cover
        .with_attached_images
        .order(:published_at, :id)
    end
  end

  def profile_redirect(message, error: false, undo_token: nil, close_editor: false)
    flash_key = error ? :profile_alert : :profile_notice

    respond_to do |format|
      format.turbo_stream do
        flash.now[flash_key] = message
        flash.now[:profile_undo_token] = undo_token
        current_user.reload
        load_profile_content

        streams = [
          turbo_stream.replace(
            "profile_content",
            partial: "application/profile_content"
          )
        ]

        if close_editor
          streams << turbo_stream.update("profile_editor", "")
        end

        render turbo_stream: streams
      end

      format.html do
        flash[flash_key] = message
        flash[:profile_undo_token] = undo_token if undo_token.present?

        redirect_to profile_path(section: profile_section),
          status: :see_other
      end
    end
  end
end