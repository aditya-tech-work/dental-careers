Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: "users/registrations"
  }
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

  authenticated :user, ->(u) { u.candidate? } do
    root to: "onboarding#show", as: :candidate_root
  end

  resource :onboarding, only: [ :show ], controller: "onboarding" do
    member do
      get :parsing_status
      patch :upload_cv
      patch :complete_profile
      patch :skip_parsing
      patch :show_cv_upload
      patch :review_profile
    end
  end

  resources :candidate_documents, only: [] do
    member { get :download }
  end

  namespace :admin do
    resources :candidate_profiles, only: [ :index, :show ]
  end

  root to: redirect("/users/sign_in")
end
