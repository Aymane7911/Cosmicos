# config/routes.rb
Rails.application.routes.draw do
  root 'home#index'
  
  get 'about', to: 'home#about'
  
  resources :events, only: [:index] do
    collection do
      post :refresh
    end
  end
  
  get 'chatbot', to: 'chatbot#index'
  post 'chatbot/ask', to: 'chatbot#ask'
end