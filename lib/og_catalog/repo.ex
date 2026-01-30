defmodule OgCatalog.Repo do
  use Ecto.Repo,
    otp_app: :og_catalog,
    adapter: Ecto.Adapters.Postgres
end
