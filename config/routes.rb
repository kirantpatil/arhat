Rails.application.routes.draw do

  # ── Auth ───────────────────────────────────────────────────────────────────
  get  "/login",  to: "sessions#new",     as: :login
  post "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  # ── Dashboard (role-aware) ─────────────────────────────────────────────────
  get "/dashboard", to: "dashboard#index", as: :dashboard

  # ── Farmers (scoped to commission agent tenant) ────────────────────────────
  resources :farmers do
    resources :lots, shallow: true do
      resources :lot_items, shallow: true
    end
  end

  # ── Cold Storage inventory ─────────────────────────────────────────────────
  resources :cold_storages, only: %i[index show]

  # ── Root ──────────────────────────────────────────────────────────────────
  root to: "dashboard#index"
end
