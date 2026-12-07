class CollectionGamesController < ApplicationController
  before_action :authenticate_user!

  def create
    @game = Game.find(params[:game_id])

    if params[:collection_id].present?
      collection = current_user.collections.find(params[:collection_id])
    else
      collection = current_user.collections.find_or_create_by!(collection_type: "saved") do |item|
        item.title = "Сохранённые"
      end
    end

    collection_game = CollectionGame.find_or_initialize_by(
      collection: collection,
      game: @game
    )

    collection_game.added_at ||= Time.current
    collection_game.save!

    if params[:from] == "catalog"
      @limit = params[:limit]

      respond_to do |format|
        format.turbo_stream { render :show }

        format.html do
          redirect_to games_path(limit: @limit), status: :see_other
        end
      end
    else
      redirect_to game_path(@game), notice: "Игра добавлена в коллекцию", status: :see_other
    end
  end

  def destroy
    collection_game = CollectionGame.find(params[:id])
    collection = current_user.collections.find(collection_game.collection_id)
    @game = collection_game.game

    collection_game.destroy!

    if params[:from] == "catalog"
      @limit = params[:limit]

      respond_to do |format|
        format.turbo_stream { render :show }

        format.html do
          redirect_to games_path(limit: @limit), status: :see_other
        end
      end
    elsif params[:from] == "game"
      redirect_to game_path(@game), notice: "Игра удалена из коллекции", status: :see_other
    else
      redirect_to collection_path(collection), notice: "Игра удалена из коллекции", status: :see_other
    end
  end
end