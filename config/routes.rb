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
    resources :access_requests, only: :index
    resources :invites, only: :create
  end

  get "invites/:token", to: "invites#use", as: :use_invite
  post "invites/create_user", to: "invites#create_user", as: :create_user

  resources :games, only: %i[index show]
  resources :posts, only: :index
  resources :collections
  resources :collection_games, only: %i[create destroy]
  resources :subscriptions, only: :create
  resources :access_requests, only: :create
  resources :feedbacks, only: :create
end