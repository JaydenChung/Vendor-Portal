defmodule VendorPortal.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      VendorPortalWeb.Telemetry,
      VendorPortal.Repo,
      {DNSCluster, query: Application.get_env(:vendor_portal, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: VendorPortal.PubSub},
      # Start a worker by calling: VendorPortal.Worker.start_link(arg)
      # {VendorPortal.Worker, arg},
      # Start to serve requests, typically the last entry
      VendorPortalWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: VendorPortal.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    VendorPortalWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
