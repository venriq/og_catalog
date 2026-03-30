defmodule OgCatalogWeb.OpenGraphObjectLive.Show do
  use OgCatalogWeb, :live_view

  alias OgCatalog.OpenGraphObjects

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        Open graph object: {@open_graph_object.page_url}
        <:subtitle>This is an open_graph_object record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/open_graph_objects"}>
            <.icon name="hero-arrow-left" />
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Page URL">{@open_graph_object.page_url}</:item>
        <:item title="OpenGraph Image URL">
          <img
            :if={@open_graph_object.og_image_url}
            src={@open_graph_object.og_image_url}
            alt={@open_graph_object.page_url}
            class="max-w-[200px] max-h-[200px] object-cover"
          />
        </:item>
        <:item title="Status">{@open_graph_object.status}</:item>
        <:item title="Error msg">{@open_graph_object.error_msg}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Open graph object")
     |> assign(:current_scope, nil)
     |> assign(:open_graph_object, OpenGraphObjects.get_open_graph_object!(id))}
  end
end
