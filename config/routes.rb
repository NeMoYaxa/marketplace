Rails.application.routes.draw do
  devise_for :users
  root "home#index"
  resource :profile, only: :show
  resources :favorites, only: :index
  resource :settings, only: %i[show update]
  patch "settings/password", to: "settings#update_password", as: :update_settings_password
  resources :listings do
    resources :comments, only: %i[create destroy]
    resource :favorite, only: %i[create destroy]
    member do
      patch :update_status
    end
  end

  namespace :admin do
    root "dashboard#index"
    resources :users, only: :index do
      member { patch :toggle_block }
    end
    resources :listings, only: %i[index destroy] do
      member do
        patch :moderate
        patch :change_status
      end
    end
    resources :categories, only: %i[index new create edit update destroy]
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
