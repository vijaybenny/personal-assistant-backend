Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      devise_for :users,
        singular: :user,
        path: "",
        path_names: {
          sign_in: "login",
          sign_out: "logout"
        },
        controllers: {
          sessions: "api/v1/sessions"
        }

      resources :wardrobe_items
      resources :outfit_recommendations, only: [:create]
    end
  end
end
