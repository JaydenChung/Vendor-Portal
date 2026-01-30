defmodule VendorPortalWeb.VendorDashboardLive do
  @moduledoc """
  The vendor dashboard where vendors can manage their information.
  """
  use VendorPortalWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        Vendor Dashboard
        <:subtitle>Manage your vendor profile and settings</:subtitle>
      </.header>

      <div class="mt-8">
        <p class="text-gray-600">
          Welcome to your vendor dashboard. This area is under construction.
        </p>

        <div class="mt-6">
          <.link navigate={~p"/"} class="text-blue-500 hover:text-blue-600 font-medium">
            &larr; Back to Home
          </.link>
        </div>
      </div>
    </Layouts.app>
    """
  end
end

