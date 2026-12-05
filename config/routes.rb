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
      
      devise_scope :user do
        post "register", to: "registrations#create"
        post "reset-password", to: "passwords#create"
        patch "reset-password", to: "passwords#update"
      end

      resources :wardrobe_items do
        collection do
          get :meta
        end
      end
      resources :outfit_recommendations, only: [:create]
      resources :outfit_recommendation_conversations, only: [:index, :show]
      resource :profile, only: %i[show update]
    end
  end
end
