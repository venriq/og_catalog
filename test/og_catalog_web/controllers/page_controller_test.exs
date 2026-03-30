defmodule OgCatalogWeb.PageControllerTest do
  use OgCatalogWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Manage OpenGraph Objects"
  end
end
