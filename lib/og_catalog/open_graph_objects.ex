defmodule OgCatalog.OpenGraphObjects do
  @moduledoc """
  The OpenGraphObjects context.
  """

  import Ecto.Query, warn: false
  alias OgCatalog.Repo

  alias OgCatalog.OpenGraphObjects.OpenGraphObject

  @doc """
  Returns the list of open_graph_objects.

  ## Examples

      iex> list_open_graph_objects()
      [%OpenGraphObject{}, ...]

  """
  def list_open_graph_objects(opts \\ []) do
    limit = Keyword.get(opts, :limit, 20)
    offset = Keyword.get(opts, :offset, 0)

    from(o in OpenGraphObject, order_by: [desc: o.inserted_at], limit: ^limit, offset: ^offset)
    |> Repo.all()
  end

  @doc """
  Gets a single open_graph_object.

  Raises `Ecto.NoResultsError` if the Open graph object does not exist.

  ## Examples

      iex> get_open_graph_object!(123)
      %OpenGraphObject{}

      iex> get_open_graph_object!(456)
      ** (Ecto.NoResultsError)

  """
  def get_open_graph_object!(id), do: Repo.get!(OpenGraphObject, id)

  @doc """
  Creates an open_graph_object.

  ## Examples

      iex> create_open_graph_object(%{field: value})
      {:ok, %OpenGraphObject{}}

      iex> create_open_graph_object(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_open_graph_object(attrs) do
    %OpenGraphObject{}
    |> OpenGraphObject.insert_changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates an open_graph_object.

  ## Examples

      iex> update_open_graph_object(open_graph_object, %{field: new_value})
      {:ok, %OpenGraphObject{}}

      iex> update_open_graph_object(open_graph_object, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_open_graph_object(%OpenGraphObject{} = open_graph_object, attrs) do
    open_graph_object
    |> OpenGraphObject.update_changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes an open_graph_object.

  ## Examples

      iex> delete_open_graph_object(open_graph_object)
      {:ok, %OpenGraphObject{}}

      iex> delete_open_graph_object(open_graph_object)
      {:error, %Ecto.Changeset{}}

  """
  def delete_open_graph_object(%OpenGraphObject{} = open_graph_object) do
    Repo.delete(open_graph_object)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking open_graph_object changes.

  ## Examples

      iex> change_open_graph_object(open_graph_object)
      %Ecto.Changeset{data: %OpenGraphObject{}}

  """
  def change_open_graph_object(%OpenGraphObject{} = open_graph_object, attrs \\ %{}) do
    OpenGraphObject.insert_changeset(open_graph_object, attrs)
  end
end
