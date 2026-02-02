defmodule OgCatalog.OpenGraphObjectsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `OgCatalog.OpenGraphObjects` context.
  """

  @doc """
  Generate a unique open_graph_object page_url.
  """
  def page_url, do: "https://www.example.com/index#{System.unique_integer([:positive])}.html"
  def og_image_url, do: "https://www.example.com/logo#{System.unique_integer([:positive])}.png"

  @doc """
  Generate a new open_graph_object.
  """
  def open_graph_object_fixture(attrs \\ %{}) do
    {:ok, open_graph_object} =
      attrs
      |> Enum.into(%{
        error_msg: nil,
        og_image_url: nil,
        page_url: page_url(),
        status: :pending
      })
      |> OgCatalog.OpenGraphObjects.create_open_graph_object()

    open_graph_object
  end
end
