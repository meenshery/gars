module GamesHelper
  def game_saved_record(game)
    return unless user_signed_in?

    game.collection_games.find do |item|
      item.collection.user_id == current_user.id &&
        item.collection.collection_type == "saved"
    end
  end

  def game_saves_count(game)
    game.collection_games.count do |item|
      item.collection.collection_type == "saved"
    end
  end
end