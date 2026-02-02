defmodule OgCatalog.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      OgCatalogWeb.Telemetry,
      OgCatalog.Repo,
      {DNSCluster, query: Application.get_env(:og_catalog, :dns_cluster_query) || :ignore},
      {Oban, Application.fetch_env!(:og_catalog, Oban)},
      {Phoenix.PubSub, name: OgCatalog.PubSub},
      # Start a worker by calling: OgCatalog.Worker.start_link(arg)
      # {OgCatalog.Worker, arg},
      # Start to serve requests, typically the last entry
      OgCatalogWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: OgCatalog.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    OgCatalogWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
