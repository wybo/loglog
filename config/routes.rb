Rails.application.routes.draw do
  # Applications (like LogiLogi) send their messages to channels, which are
  # read as feeds and periodicals. Apps and channels are found by name.
  resources :apps, only: :index do
    resources :messages, only: %i[show create]

    resources :channels, only: %i[index show] do
      resources :periods, only: :show
      resource :feed, only: :show
    end
  end

  # Returns 200 if the app boots without exceptions, for monitoring
  get "up" => "rails/health#show", as: :rails_health_check

  root "apps#index"
end
