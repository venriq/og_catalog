defmodule OgCatalog.Services.OpenGraphService do
  @moduledoc """
  Module providing services related to Open Graph objects,
  including creation and processing.
  """

  alias OgCatalog.OpenGraphObjects
  alias OgCatalog.Workers.ProcessPageUrl
  alias OgCatalog.Workers.ProcessPageUrlArgs

  def create_and_process(attrs) do
    with {:ok, open_graph_object} <- OpenGraphObjects.create_open_graph_object(attrs),
         {:ok, _job} <- enqueue_processing_job(open_graph_object) do
      {:ok, open_graph_object}
    else
      error -> error
    end
  end

  defp enqueue_processing_job(open_graph_object) do
    open_graph_object
    |> ProcessPageUrlArgs.new()
    |> ProcessPageUrl.new()
    |> Oban.insert()
  end
end
