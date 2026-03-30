defmodule OgCatalog.OpenGraphObjects.OpenGraphObject do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "open_graph_objects" do
    field :page_url, :string
    field :og_image_url, :string

    field :status, Ecto.Enum,
      values: [:pending, :processing, :processed, :failed],
      default: :pending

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
    |> validate_success_or_error()
    |> Ecto.Changeset.put_change(:updated_at, DateTime.utc_now() |> DateTime.truncate(:second))
  end

  @doc false
  defp validate_success_or_error(changeset) do
    has_og_image = Ecto.Changeset.get_change(changeset, :og_image_url) != nil
    has_error_msg = Ecto.Changeset.get_change(changeset, :error_msg) != nil

    if has_og_image or has_error_msg do
      changeset
    else
      Ecto.Changeset.add_error(
        changeset,
        :base,
        "either og_image_url or error_msg must be provided"
      )
    end
  end
end
