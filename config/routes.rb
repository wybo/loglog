ActionController::Routing::Routes.draw do |map|
  # The priority is based upon order of creation: first created -> highest priority.

  # See how all your routes lay out with "rake routes"

  map.root :controller => 'apps', :action => 'index'

  map.resources :apps do |apps|
    apps.resources :messages

    apps.resources :channels do |channels|
      channels.resources :periods
      channels.resource :feed
    end
  end
end
