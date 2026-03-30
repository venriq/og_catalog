defmodule OgCatalog.Repo.Migrations.CreateOpenGraphObjects do
  use Ecto.Migration

  def change do
    create table(:open_graph_objects, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :page_url, :string, null: false
      add :og_image_url, :string
      add :status, :string, null: false, default: "pending"
      add :error_msg, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:open_graph_objects, [:page_url])

    execute(
      "create index open_graph_objects_inserted_at_index on public.open_graph_objects (inserted_at DESC)"
    )
  end
end
