class GamesController < ApplicationController
  GENERAL_TAGS = [
    "Инди",
    "Атмосферная",
    "Сюжетная",
    "Выразительный саундтрек",
    "Авторская стилизация",
    "2D",
    "3D"
  ].freeze

  def index
    @catalog_filters = params.permit(:q, genre_ids: [], mode_ids: [], platform_ids: []).to_h.symbolize_keys
    @catalog_filters[:q] = @catalog_filters[:q].to_s.strip
    @catalog_filters.compact_blank!

    @genres = Genre.joins(:games).merge(Game.catalog).distinct.order(:name)
    @modes = Mode.joins(:games).merge(Game.catalog).distinct.order(:name)
    @platforms = Platform.joins(:games).merge(Game.catalog).distinct.order(:name)

    games = Game.catalog

    if @catalog_filters[:q].present?
      query = Game.sanitize_sql_like(@catalog_filters[:q].downcase)
      games = games.where("LOWER(games.title) LIKE ?", "%#{query}%")
    end

    if @catalog_filters[:genre_ids].present?
      games = games.joins(:genres).where(genres: { id: @catalog_filters[:genre_ids] })
    end

    if @catalog_filters[:mode_ids].present?
      games = games.joins(:modes).where(modes: { id: @catalog_filters[:mode_ids] })
    end

    if @catalog_filters[:platform_ids].present?
      games = games.joins(:platforms).where(platforms: { id: @catalog_filters[:platform_ids] })
    end

    games = games.distinct

    @limit = [params[:limit].to_i, 22].max
    @total_games = games.count
    @limit = [@limit, @total_games].min

    @games = games.preload(collection_games: :collection).order(:title).limit(@limit)
    @promo_games = @catalog_filters.empty? ? Game.promo.order(:id).limit(3) : []
  end

  def show
    @game = Game.preload(:genres, :tags, :platforms, collection_games: :collection).find(params[:id])
    @recommended_games = recommended_games_for(@game)
  end

  private

  def recommended_games_for(game)
    genres = game.genres.map(&:name)
    tags = game.tags.map(&:name)

    candidates = Game.catalog
      .where.not(id: game.id)
      .joins(:game_genres)
      .where(game_genres: { genre_id: game.genre_ids })
      .distinct
      .preload(:genres, :tags, collection_games: :collection)

    recommendations = candidates.filter_map do |candidate|
      shared_genres = genres & candidate.genres.map(&:name)
      shared_tags = (tags & candidate.tags.map(&:name)) - genres
      specific_tags = shared_tags - GENERAL_TAGS

      next if shared_genres.empty? || specific_tags.empty?
      next if shared_genres.size < 2 && shared_tags.size < 2

      [candidate, shared_genres.size, specific_tags.size, shared_tags.size]
    end

    recommendations
      .sort_by { |candidate, genres_count, specific_count, tags_count| [-genres_count, -specific_count, -tags_count, candidate.title.downcase] }
      .first(12)
      .map(&:first)
  end
end