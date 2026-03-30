defmodule OgCatalogWeb.OpenGraphObjectLiveTest do
  use OgCatalogWeb.ConnCase

  import Phoenix.LiveViewTest
  import OgCatalog.OpenGraphObjectsFixtures

  @valid_create_attrs %{page_url: "http://www.example.com"}
  @nil_create_attrs %{page_url: nil}
  @invalid_create_attrs %{page_url: "invalid_url_format"}
  defp create_open_graph_object(_) do
    open_graph_object = open_graph_object_fixture()

    %{open_graph_object: open_graph_object}
  end

  describe "Index" do
    setup [:create_open_graph_object]

    test "lists all open_graph_objects", %{conn: conn, open_graph_object: open_graph_object} do
      {:ok, _index_live, html} = live(conn, ~p"/open_graph_objects")

      assert html =~ "Manage OpenGraph Objects"
      assert html =~ open_graph_object.page_url
    end

    test "saves new open_graph_object", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/open_graph_objects")

      assert render(index_live) =~ "Page URL"

      assert index_live
             |> form("#open_graph_object-form", open_graph_object: @nil_create_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert index_live
             |> form("#open_graph_object-form", open_graph_object: @invalid_create_attrs)
             |> render_change() =~ "has invalid format"

      assert index_live
             |> form("#open_graph_object-form", open_graph_object: @valid_create_attrs)
             |> render_submit()

      html = render(index_live)
      assert html =~ "Open graph object created successfully"
      assert html =~ "http://www.example.com"
    end

    test "load more button is hidden when items are below page size", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/open_graph_objects")
      refute has_element?(index_live, "button", "Load more")
    end

    test "load more button appears and loads additional items", %{conn: conn} do
      for _ <- 1..5, do: open_graph_object_fixture()
      {:ok, index_live, _html} = live(conn, ~p"/open_graph_objects")
      assert has_element?(index_live, "button", "Load more")
      index_live |> element("button", "Load more") |> render_click()
      refute has_element?(index_live, "button", "Load more")
    end

    test "deletes open_graph_object in listing", %{
      conn: conn,
      open_graph_object: open_graph_object
    } do
      {:ok, index_live, _html} = live(conn, ~p"/open_graph_objects")

      assert index_live
             |> element("#open_graph_objects-#{open_graph_object.id} button", "Delete")
             |> render_click()

      refute has_element?(index_live, "#open_graph_objects-#{open_graph_object.id}")
    end
  end

  describe "Show" do
    setup [:create_open_graph_object]

    test "displays open_graph_object", %{conn: conn, open_graph_object: open_graph_object} do
      {:ok, _show_live, html} = live(conn, ~p"/open_graph_objects/#{open_graph_object}")

      assert html =~ "Show Open graph object"
      assert html =~ open_graph_object.page_url
    end
  end
end
