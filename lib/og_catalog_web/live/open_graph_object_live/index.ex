defmodule OgCatalogWeb.OpenGraphObjectLive.Index do
  use OgCatalogWeb, :live_view

  alias OgCatalog.OpenGraphObjects
  alias OgCatalog.OpenGraphObjects.OpenGraphObject
  alias OgCatalog.Services.OpenGraphService

  @impl true
  def mount(_params, _session, socket) do
    Phoenix.PubSub.subscribe(OgCatalog.PubSub, "open_graph_objects")

    open_graph_object = %OpenGraphObject{}

    {:ok,
     socket
     |> assign(:page_title, "Manage OpenGraph Objects")
     |> assign(:current_scope, nil)
     |> stream(:open_graph_objects, list_open_graph_objects())
     |> assign(:open_graph_object, open_graph_object)
     |> assign(:form, to_form(OpenGraphObjects.change_open_graph_object(open_graph_object)))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_scope={@current_scope}>
      <.header>
        {@page_title}
      </.header>

      <div class="grid gap-8">
        <section>
          <.form for={@form} id="open_graph_object-form" phx-change="validate" phx-submit="save">
            <.input field={@form[:page_url]} type="text" label="Page URL" />
            <footer>
              <.button phx-disable-with="Saving...">Save</.button>
            </footer>
          </.form>
        </section>

        <section>
          <h2 class="text-xl font-bold">Open Graph Objects</h2>
          <.table
            id="open_graph_objects"
            rows={@streams.open_graph_objects}
            row_click={
              fn {_id, open_graph_object} ->
                JS.navigate(~p"/open_graph_objects/#{open_graph_object}")
              end
            }
          >
            <:col :let={{_id, open_graph_object}} label="Page URL">{open_graph_object.page_url}</:col>
            <:col :let={{_id, open_graph_object}} label="Status">{open_graph_object.status}</:col>
            <:col :let={{_id, open_graph_object}} label="OpenGraph Image URL">
              <img
                :if={open_graph_object.og_image_url}
                src={open_graph_object.og_image_url}
                alt={open_graph_object.page_url}
                class="max-w-[100px] max-h-[100px] object-cover"
              />
            </:col>
            <:action :let={{id, open_graph_object}}>
              <.button
                phx-click={JS.push("delete", value: %{id: open_graph_object.id}) |> hide("##{id}")}
                data-confirm="Are you sure?"
              >
                Delete
              </.button>
            </:action>
          </.table>
        </section>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def handle_event("validate", %{"open_graph_object" => params}, socket) do
    changeset =
      OpenGraphObjects.change_open_graph_object(socket.assigns.open_graph_object, params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"open_graph_object" => params}, socket) do
    case OpenGraphService.create_and_process(params) do
      {:ok, _open_graph_object} ->
        {:noreply,
         socket
         |> put_flash(:info, "Open graph object created successfully")
         |> stream(:open_graph_objects, list_open_graph_objects(), reset: true)
         |> assign(:open_graph_object, %OpenGraphObject{})
         |> assign(:form, to_form(OpenGraphObjects.change_open_graph_object(%OpenGraphObject{})))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset, action: :insert))}
    end
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    open_graph_object = OpenGraphObjects.get_open_graph_object!(id)

    case OpenGraphObjects.delete_open_graph_object(open_graph_object) do
      {:ok, _deleted} ->
        {:noreply, stream_delete(socket, :open_graph_objects, open_graph_object)}

      {:error, _reason} ->
        {:noreply,
         socket
         |> put_flash(:error, "Could not delete open graph object")}
    end
  end

  @impl true
  def handle_info({:open_graph_object_updated, updated_object}, socket) do
    {:noreply, stream_insert(socket, :open_graph_objects, updated_object, at: 0)}
  end

  defp list_open_graph_objects() do
    OpenGraphObjects.list_open_graph_objects()
  end
end
