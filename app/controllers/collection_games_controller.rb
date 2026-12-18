class CollectionGamesController < ApplicationController
  before_action :authenticate_user!

  def create
    @game = Game.find(params[:game_id])

    if params[:collection_id].present?
      collection = current_user.collections.find(params[:collection_id])
    else
      collection = current_user.saved_collection
    end

    collection_game = CollectionGame.find_or_initialize_by(collection: collection, game: @game)
    collection_game.added_at ||= Time.current
    collection_game.save!

    if %w[catalog recommendations game].include?(params[:from])
      respond_to_save
    else
      redirect_to game_path(@game), notice: "Игра добавлена в коллекцию", status: :see_other
    end
  end

  def destroy
    collection_game = CollectionGame.find(params[:id])
    collection = current_user.collections.find(collection_game.collection_id)
    @game = collection_game.game

    collection_game.destroy!

    if %w[catalog recommendations game].include?(params[:from])
      respond_to_save
    else
      redirect_to collection_path(collection), notice: "Игра удалена из коллекции", status: :see_other
    end
  end

  private

  def respond_to_save
    case params[:from]
    when "catalog"
      filters = params.permit(:q, genre_ids: [], style_ids: [], platform_ids: [],  atmosphere_ids: [], mode_ids: []).to_h.symbolize_keys.compact_blank
      @save_params = filters.merge(from: "catalog", limit: params[:limit])
      return_path = games_path(filters.merge(limit: params[:limit]))
    when "recommendations"
      source_game = Game.find_by(id: params[:source_game_id]) || @game
      @save_params = { from: "recommendations", source_game_id: source_game.id }
      return_path = game_path(source_game)
    else
      @save_params = { from: "game" }
      return_path = game_path(@game)
    end

    respond_to do |format|
      format.turbo_stream { render :show }
      format.html { redirect_to return_path, status: :see_other }
    end
  end
end