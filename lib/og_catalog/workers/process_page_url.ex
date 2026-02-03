defmodule OgCatalog.Workers.ProcessPageUrl do
  @moduledoc """
  Module defining a worker to process page URLs
  and extract Open Graph metadata.
  """

  use Oban.Worker, queue: :default

  alias OgCatalog.OpenGraphObjects
  alias OgCatalog.Workers.ProcessPageUrlArgs

  @impl Oban.Worker
  def perform(%Oban.Job{args: args}) do
    case ProcessPageUrlArgs.extract(args) do
      {:ok, {id, page_url}} -> process_page_url(id, page_url)
      {:error, reason} -> {:error, reason}
    end
  end

  defp process_page_url(id, page_url) do
    open_graph_object = OpenGraphObjects.get_open_graph_object!(id)

    case fetch_page_metadata(page_url) do
      {:ok, metadata} ->
        OpenGraphObjects.update_open_graph_object(
          open_graph_object,
          %{og_image_url: metadata["image_url"], status: :processed}
        )
        :ok

      {:error, reason} ->
        OpenGraphObjects.update_open_graph_object(
          open_graph_object,
          %{error_msg: inspect(reason), status: :failed}
        )
        {:error, reason}
    end
  end

  defp fetch_page_metadata(page_url) do
    # Here you would implement the actual logic to fetch and parse the page metadata.
    # For the sake of this example, we are returning a mock response.

    %{"image_url" => "https://www.phoenixframework.org/images/icon.svg"}
    |> then(&{:ok, &1})
  end
end
