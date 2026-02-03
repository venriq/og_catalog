defmodule OgCatalog.OpenGraphObjects.OpenGraphObject do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "open_graph_objects" do
    field :page_url, :string
    field :og_image_url, :string
    field :status, Ecto.Enum, values: [:pending, :processing, :processed, :failed], default: :pending
    field :error_msg, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def insert_changeset(open_graph_object, attrs) do
    open_graph_object
    |> cast(attrs, [:page_url])
    |> validate_required([:page_url])
    |> validate_format(:page_url, ~r/^https?:\/\/\S+$/)
    |> unique_constraint(:page_url)
  end

  @doc false
  def update_changeset(open_graph_object, attrs) do
    open_graph_object
    |> cast(attrs, [:og_image_url, :status, :error_msg])
    |> validate_required([:status])
  end
end
