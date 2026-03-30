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
      {:ok, metadata} -> update_with_metadata(open_graph_object, metadata)
      {:error, %OpenGraph.Error{} = error} -> update_with_error(open_graph_object, format_og_error(error))
      {:error, reason} -> update_with_error(open_graph_object, to_string(reason))
    end
  end

  defp format_og_error(%OpenGraph.Error{reason: {_type, message}}), do: to_string(message)
  defp format_og_error(%OpenGraph.Error{reason: reason}), do: to_string(reason)

  defp update_with_metadata(%OpenGraphObject{} = open_graph_object, %OpenGraph{} = metadata) do
    {og_image_url, error_msg} =
      if is_nil(metadata.image) do
        {nil, "open graph image tag not found"}
      else
        {metadata.image, nil}
      end

    case OpenGraphObjects.update_open_graph_object(
           open_graph_object,
           %{og_image_url: og_image_url, status: :processed, error_msg: error_msg}
         ) do
      {:ok, updated_object} ->
        broadcast_update(updated_object)
        :ok

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp update_with_error(%OpenGraphObject{} = open_graph_object, message) do
    case OpenGraphObjects.update_open_graph_object(
           open_graph_object,
           %{error_msg: message, status: :failed}
         ) do
      {:ok, updated_object} ->
        broadcast_update(updated_object)
        {:cancel, message}

      {:error, reason} ->
        {:cancel, reason}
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
