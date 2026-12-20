module LogoHelper
  def logo_cover_urls
    Dir.glob(
      Rails.root.join(
        "app/assets/images/games/games_covers/*.{webp,avif,png,jpg,jpeg}"
      ).to_s
    ).sort.map do |path|
      image_path("games/games_covers/#{File.basename(path)}")
    end
  end
end