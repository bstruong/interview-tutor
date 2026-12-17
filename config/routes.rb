Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  namespace :typing do
    resource :session, only: :show
    resources :coach_turns, only: :create
  end

  namespace :voice do
    resource :session, only: :show do
      post :finish
    end
    resources :spoken_turns, only: :create
  end

  get "history", to: "history/sessions#index", as: :history
  get "history/:id", to: "history/sessions#show", as: :history_session

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"
end
