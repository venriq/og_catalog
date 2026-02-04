defmodule OgCatalog.Workers.ProcessPageUrlArgs do
  @moduledoc """
  Creates a map of arguments for the ProcessPageUrl worker.
  """

  def new(open_graph_object) do
    %{
      "id" => open_graph_object.id,
      "page_url" => open_graph_object.page_url
    }
  end

  def extract(args) do
    case args do
      %{"id" => id, "page_url" => page_url} -> {:ok, {id, page_url}}
      _ -> {:error, "Invalid job arguments"}
    end
  end
end
