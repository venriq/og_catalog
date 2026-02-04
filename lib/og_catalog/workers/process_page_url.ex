defmodule OgCatalog.Workers.ProcessPageUrl do
  @moduledoc """
  Module defining a worker to process page URLs
  and extract Open Graph metadata.
  """

  use Oban.Worker, queue: :default

  alias OgCatalog.OpenGraphObjects
  alias OgCatalog.OpenGraphObjects.OpenGraphObject
  alias OgCatalog.Workers.ProcessPageUrlArgs

  defp open_graph_module do
    Application.get_env(:og_catalog, :open_graph_module, OpenGraph)
  end

  @impl Oban.Worker
  def perform(%Oban.Job{args: args}) do
    case ProcessPageUrlArgs.extract(args) do
      {:ok, {id, page_url}} -> process_page_url(id, page_url)
      {:error, reason} -> {:error, reason}
    end
  end

  defp process_page_url(id, page_url) do
    open_graph_object = OpenGraphObjects.get_open_graph_object!(id)

    case open_graph_module().fetch(page_url) do
      {:ok, metadata} -> update_metadata(open_graph_object, metadata)
      {:error, error} -> update_metadata(open_graph_object, error)
    end
  end

  defp update_metadata(%OpenGraphObject{} = open_graph_object, %OpenGraph{} = metadata) do
    case OpenGraphObjects.update_open_graph_object(
           open_graph_object,
           %{og_image_url: metadata.image, status: :processed}
         ) do
      {:ok, updated_object} -> broadcast_update(updated_object)
                               :ok
      {:error, reason} -> {:error, reason}
    end
  end

  defp update_metadata(%OpenGraphObject{} = open_graph_object, %OpenGraph.Error{} = error) do
    {_error_type, message} = error.reason

    case OpenGraphObjects.update_open_graph_object(
           open_graph_object,
           %{error_msg: message, status: :failed}
         ) do
      {:ok, updated_object} -> broadcast_update(updated_object)
                               {:error, message}
      {:error, reason} -> {:error, reason}
    end
  end

  defp broadcast_update(open_graph_object) do
    Phoenix.PubSub.broadcast(
      OgCatalog.PubSub,
      "open_graph_objects",
      {:open_graph_object_updated, open_graph_object}
    )
  end
end
