class Game < ApplicationRecord
  RELEASE_STATUSES = %w[upcoming released].freeze

  has_many :reviews, dependent: :destroy
  has_many :dlcs, dependent: :destroy
  has_many :offers, dependent: :destroy

  has_many :game_developers, dependent: :destroy
  has_many :developers, through: :game_developers

  has_many :game_publishers, dependent: :destroy
  has_many :publishers, through: :game_publishers

  has_many :game_genres, dependent: :destroy
  has_many :genres, through: :game_genres

  has_many :game_tags, dependent: :destroy
  has_many :tags, through: :game_tags

  has_many :game_platforms, dependent: :destroy
  has_many :platforms, through: :game_platforms

  has_many :collection_games, dependent: :destroy
  has_many :collections, through: :collection_games

  has_many :series_games, dependent: :destroy
  has_many :series, through: :series_games

  has_many :game_modes, dependent: :destroy
  has_many :modes, through: :game_modes

  has_many :outgoing_relations,
           class_name: "GameRelation",
           foreign_key: :game_from_id,
           dependent: :destroy

  has_many :incoming_relations,
           class_name: "GameRelation",
           foreign_key: :game_to_id,
           dependent: :destroy

  validates :title, :slug, presence: true
  validates :slug, uniqueness: true
  validates :release_status, inclusion: { in: RELEASE_STATUSES }

  scope :catalog, -> { where.not(cover_wide: [nil, ""]) }
  scope :promo, -> { catalog.where.not(video_filename: [nil, ""]) }

  scope :upcoming, -> {
    where(release_status: "upcoming")
      .where("release_date IS NULL OR release_date >= ?", Date.current)
  }

  scope :released, -> {
    where(release_status: "released")
      .or(where(release_status: "upcoming").where("release_date < ?", Date.current))
  }

  scope :recently_released, -> {
    released.where(release_date: (Date.current - 29)..Date.current)
  }

  def effective_release_status
    if release_status == "upcoming" && release_date.present? && release_date < Date.current
      "released"
    else
      release_status
    end
  end

  def catalog_cover_path
    return if cover_filename.blank?
    return cover_filename if cover_wide.blank?

    "games/games_covers/#{File.basename(cover_filename)}"
  end

  def screenshot_paths
    screenshots.map do |filename|
      "games/games_screenshots/#{slug}/#{filename}"
    end
  end

  def gallery_paths
    cover_path = cover_wide.present? ? "games/games_covers_wide/#{cover_wide}" : catalog_cover_path

    [cover_path, *screenshot_paths].compact
  end
end