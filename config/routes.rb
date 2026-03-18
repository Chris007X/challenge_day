Rails.application.routes.draw do
  devise_for :users

  # Onboarding (public)
  get "start", to: "onboarding_sessions#new", as: :start_onboarding
  resources :onboarding_sessions, only: [ :create ] do
    member do
      patch :advance
      post  :complete
    end
  end

  # Dashboard tabs (authenticated)
  get "today", to: "dashboard#today", as: :today
  get "next",  to: "dashboard#next",  as: :next_challenges
  get "later", to: "dashboard#later", as: :later

  # Goals + Steps
  resources :goals do
    member do
      post :generate_steps
      patch :abandon
    end
    resources :steps, only: [ :create, :update, :destroy ] do
      member do
        patch :complete
        patch :reorder
      end
      resources :sub_steps, only: [ :create, :update, :destroy ] do
        member do
          patch :complete
        end
      end
    end
    resources :quizzes, only: [ :show ] do
      resources :quiz_answers, only: [ :create ]
    end
  end

  # Daily challenges
  resources :daily_challenges, only: [ :index, :show ] do
    member do
      patch :complete
    end
    collection do
      get :random
    end
  end

  # Gamification
  get "profile", to: "profiles#show", as: :profile

  # Brand offers
  resources :brand_offers, only: [ :index, :show ]

  root to: "pages#home"
  get "up" => "rails/health#show", as: :rails_health_check
end
