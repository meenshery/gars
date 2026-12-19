module MediaNavigation
  private

  def media_feed_filters
    params.permit(:q, :category, :open_post).to_h.symbolize_keys.compact_blank
  end

  def media_return_path(post, open_comments: false)
    if params[:from] == "feed"
      filters = media_feed_filters
      filters[:open_post] = post.id if open_comments

      posts_path(filters.merge(anchor: "post_#{post.id}"))
    else
      post_path(post, anchor: ("comments_#{post.id}" if open_comments))
    end
  end
end