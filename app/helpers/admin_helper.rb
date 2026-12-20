module AdminHelper
  def admin_post_status_labels
    {
      "published" => "Опубликовано",
      "scheduled" => "Запланировано"
    }
  end

  def admin_post_status(post)
    post.scheduled? ? "scheduled" : post.status
  end

  def admin_search_params
    params.permit(:query, :category, :status, :author_id)
      .to_h.compact_blank
  end

  def admin_date(time, format = "%d.%m.%Y")
    time.in_time_zone(Post::PUBLICATION_ZONE).strftime(format)
  end

  def admin_post_thumbnail(post)
    attachment = post.images.first || (post.cover if post.cover.attached?)

    if attachment&.variable?
      url_for(
        attachment.variant(
          resize_to_fill: [112, 112],
          format: :webp
        )
      )
    else
      admin_post_cover_source(post)
    end
  rescue Propshaft::MissingAssetError
    nil
  end
end