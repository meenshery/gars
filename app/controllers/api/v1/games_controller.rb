class Api::V1::GamesController < ApplicationController
  def index
    @games = Game
      .preload(:platforms, :genres)
      .order(:title)
  end

  def upcoming
    @games = Game
      .upcoming
      .preload(:platforms, :genres)
      .order(:release_date, :title)

    render :index
  end

  def recently_released
    @games = Game
      .recently_released
      .preload(:platforms, :genres)
      .order(release_date: :desc, title: :asc)

    render :index
  end
end