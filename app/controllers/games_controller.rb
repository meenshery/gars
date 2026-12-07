class GamesController < ApplicationController
  def index
    @limit = params[:limit].to_i
    @limit = 22 if @limit < 22

    @total_games = Game.catalog.count
    @limit = [@limit, @total_games].min

    @games = Game
      .catalog
      .preload(collection_games: :collection)
      .order(:title)
      .limit(@limit)
  end

  def show
    @game = Game.preload(:genres, :tags).find(params[:id])

    return unless user_signed_in?

    current_user.collections.find_or_create_by!(collection_type: "saved") do |collection|
      collection.title = "Сохранённые"
    end

    @collections = current_user.collections.order(:created_at, :id)
    @collection_games = CollectionGame
      .where(game: @game, collection: @collections)
      .index_by(&:collection_id)
  end
end