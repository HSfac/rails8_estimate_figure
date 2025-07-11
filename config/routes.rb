Rails.application.routes.draw do
  # Estimate Templates routes
  resources :estimate_templates, only: [:index, :show] do
    member do
      get :use_template
      post :generate_from_template
    end
  end
  devise_for :users
  
  # Root route - 홈페이지로 변경
  root "home#index"
  
  # Chat routes - 채팅 전용 라우팅
  get "chat", to: "chat#show"
  post "chat", to: "chat#create"
  get "chat/new", to: "chat#new_chat", as: "new_chat"
  post "chat/new", to: "chat#new_chat"
  
  # 프로젝트 기반 채팅 라우팅
  get "projects/:id/chat", to: "chat#show", as: "project_chat"
  
  # Projects routes
  resources :projects do
    resources :requirements, only: [:create, :show]
    resources :messages, only: [:create], controller: 'chat'
    member do
      get :estimate, to: "estimates#show"
      get "estimate.pdf", to: "estimates#pdf"
    end
  end
  
  # Enhanced estimates routes
  resources :estimates, only: [:show] do
    member do
      get :enhanced_pdf
    end
  end
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
