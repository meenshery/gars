Rails.application.routes.draw do
  root "welcome#index"

  get "about", to: "welcome#about", as: :about

  namespace :api, format: "json" do
    namespace :v1 do
      get "games/index"
      get "games/upcoming"
      get "games/recently_released"
    end
  end

  devise_for :users

  resource :profile, only: :show

  namespace :admin do
    root "posts#index"

    resources :posts, except: :show
    resources :games, only: :index
    resources :subscriptions, only: :index
  end

  resources :games, only: %i[index show]
  resources :collections
  resources :collection_games, only: %i[create destroy]
  resources :subscriptions, only: :create
  resources :feedbacks, only: :create
end