defmodule OgCatalogWeb.Router do
  use OgCatalogWeb, :router
  import Oban.Web.Router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {OgCatalogWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", OgCatalogWeb do
    pipe_through :browser
    oban_dashboard("/oban")

    live "/", OpenGraphObjectLive.Index, :index
    live "/open_graph_objects", OpenGraphObjectLive.Index, :index
    live "/open_graph_objects/:id", OpenGraphObjectLive.Show, :show
  end

  # Other scopes may use custom stacks.
  # scope "/api", OgCatalogWeb do
  #   pipe_through :api
  # end
end
