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

  def media_avatar_source(user, size: 96)
    if AvatarPreset.valid?(
      user.avatar_color,
      user.avatar_character
    )
      return constructed_avatar_path(
        color: user.avatar_color,
        character: user.avatar_character,
        format: :svg
      )
    end

    if user.admin?
      avatar = user.avatar_image

      if avatar.attached?
        return url_for(avatar) unless avatar.variable?

        return url_for(
          avatar.variant(
            resize_to_fill: [size, size],
            format: :webp
          )
        )
      end

      return image_path(
        user.avatar.presence || "profile/avatar_default.webp"
      )
    end

    constructed_avatar_path(
      color: "default",
      character: "none",
      format: :svg
    )
  rescue Propshaft::MissingAssetError
    constructed_avatar_path(
      color: "default",
      character: "none",
      format: :svg
    )
  end

  def media_post_time(time)
    now = Time.current.in_time_zone(Post::PUBLICATION_ZONE)
    published_at = time.in_time_zone(Post::PUBLICATION_ZONE)
    elapsed = now - published_at

    if elapsed.negative? || published_at.to_date < now.to_date - 1
      return published_at.strftime("%d.%m")
    end

    return "только что" if elapsed < 1.minute
    return "1 день назад" if elapsed >= 1.day

    distance = time_ago_in_words(published_at, locale: :ru)

    "#{distance.sub(/минута\z/, "минуту")} назад"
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