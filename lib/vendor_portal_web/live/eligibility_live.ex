defmodule VendorPortalWeb.EligibilityLive do
  @moduledoc """
  The payout eligibility check flow.
  """
  use VendorPortalWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.marketing flash={@flash}>
      <div class="min-h-screen bg-white">
        <%!-- Header --%>
        <header class="bg-white border-b border-gray-200">
          <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex items-center justify-between h-16">
              <div class="flex items-center gap-3">
                <div class="w-10 h-10 bg-blue-500 rounded-lg flex items-center justify-center">
                  <.icon name="hero-document-text" class="w-5 h-5 text-white" />
                </div>
                <div>
                  <div class="font-semibold text-gray-900">TechCorp Supplier Portal</div>
                  <div class="text-sm text-gray-500">TechCorp Solutions LLC</div>
                </div>
              </div>

              <div class="flex items-center gap-2 px-3 py-1.5 border border-amber-300 rounded-full text-amber-600 text-sm font-medium">
                <.icon name="hero-clock" class="w-4 h-4" /> Demo Mode
              </div>
            </div>
          </div>
        </header>

        <div class="h-1 bg-gradient-to-r from-blue-500 to-blue-400"></div>

        <main class="max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-16">
          <div class="text-center mb-8">
            <h1 class="text-2xl font-bold text-gray-900 mb-2">Payout Eligibility</h1>
            <p class="text-gray-500">Quick setup to receive payments faster</p>
          </div>

          <div class="bg-white border border-gray-200 rounded-xl p-8">
            <p class="text-gray-600 mb-6">
              This eligibility check is under construction. You'll be able to complete:
            </p>
            <ul class="space-y-2 mb-8">
              <li class="flex items-center gap-2 text-gray-600">
                <.icon name="hero-check-circle" class="w-5 h-5 text-emerald-500" />
                Payment currency selection
              </li>
              <li class="flex items-center gap-2 text-gray-600">
                <.icon name="hero-check-circle" class="w-5 h-5 text-emerald-500" />
                Bank account details
              </li>
              <li class="flex items-center gap-2 text-gray-600">
                <.icon name="hero-check-circle" class="w-5 h-5 text-emerald-500" />
                Basic business info
              </li>
            </ul>

            <.link
              navigate={~p"/onboarding"}
              class="text-blue-500 hover:text-blue-600 font-medium inline-flex items-center gap-1"
            >
              <.icon name="hero-arrow-left" class="w-4 h-4" /> Back to onboarding options
            </.link>
          </div>
        </main>
      </div>
    </Layouts.marketing>
    """
  end
end

