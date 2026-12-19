module PostsHelper
  def admin_post_cover_source(post)
    if post.images.attached?
      url_for(post.images.first)
    elsif post.cover.attached? && post.cover.blob.persisted?
      url_for(post.cover)
    elsif post.cover_filename.present?
      filename = post.cover_filename.strip
      filename += ".webp" if File.extname(filename).blank?

      image_path("posts/#{filename}")
    end
  end

  def media_avatar_source(user)
    return url_for(user.avatar_image) if user.avatar_image.attached?

    image_path(user.avatar.presence || "profile/avatar_default.webp")
  rescue Propshaft::MissingAssetError
    image_path("profile/avatar_default.webp")
  end

  def post_image_sources(post)
    sources = post.images.map { |image| url_for(image) }

    if post.cover.attached?
      sources.prepend(url_for(post.cover))
    elsif post.cover_filename.present?
      filename = post.cover_filename.strip
      filename += ".webp" if File.extname(filename).blank?

      sources.prepend(image_path("posts/#{filename}"))
    end

    sources
  rescue Propshaft::MissingAssetError
    sources
  end

  def media_feed_params
    params.permit(:q, :category, :open_post).to_h.symbolize_keys.compact_blank
  end

  def media_context_params(feed)
    feed ? media_feed_params.merge(from: "feed") : {}
  end
end