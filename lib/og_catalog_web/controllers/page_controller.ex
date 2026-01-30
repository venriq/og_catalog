defmodule OgCatalogWeb.PageController do
  use OgCatalogWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
