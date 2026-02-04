defmodule OgCatalog.Workers.ProcessPageUrl do
  @moduledoc """
  Module defining a worker to process page URLs
  and extract Open Graph metadata.
  """

  use Oban.Worker, queue: :default

  alias OgCatalog.OpenGraphObjects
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

    case fetch_opengraph_metadata(page_url) do
      {:ok, metadata} ->
        OpenGraphObjects.update_open_graph_object(
          open_graph_object,
          %{og_image_url: metadata.image, status: :processed}
        )
        :ok

      {:error, error} ->
        OpenGraphObjects.update_open_graph_object(
          open_graph_object,
          %{error_msg: error.reason, status: :failed}
        )
        {:error, error.reason}
    end
  end

  defp fetch_opengraph_metadata(page_url) do
    open_graph_module().fetch(page_url)
    |> case do
      {:ok, metadata} -> {:ok, metadata}
      {:error, %OpenGraph.Error{reason: {_error_type, message}}} -> {:error, %{reason: message}}
    end
  end
end
