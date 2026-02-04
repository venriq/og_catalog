{:ok, _} = Application.ensure_all_started(:mox)

Mox.defmock(OpenGraphMock, for: OgCatalog.OpenGraphBehaviour)

ExUnit.start()

Ecto.Adapters.SQL.Sandbox.mode(OgCatalog.Repo, :manual)
