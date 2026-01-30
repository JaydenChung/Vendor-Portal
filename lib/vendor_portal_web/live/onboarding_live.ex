defmodule VendorPortalWeb.OnboardingLive do
  @moduledoc """
  The vendor onboarding flow for new vendors to register.
  Multi-step process for payment setup and eligibility.
  """
  use VendorPortalWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    # Default entity info - in production this would come from the URL/session
    entity = %{
      name: "TechCorp Supplier Portal",
      company: "TechCorp Solutions LLC"
    }

    socket =
      socket
      |> assign(:entity, entity)
      |> assign(:flow, nil)
      |> assign(:current_step, 1)
      |> assign(:total_steps, 2)
      |> assign(:completed, false)
      |> assign(:demo_mode, true)
      |> assign(:bank_setup_method, "manual")
      |> assign(:show_bank_section, false)
      |> assign(:form, to_form(default_params(), as: :onboarding))
      |> assign(:confirmation_checked, false)

    {:ok, socket}
  end

  defp default_params do
    %{
      # Step 1: Payment Details
      "payout_currency" => "",
      "remittance_email" => "",
      # Step 1: Bank Account
      "account_holder_name" => "",
      "account_holder_type" => "",
      "routing_number" => "",
      "account_number" => "",
      # Step 2: Business Details
      "business_name" => "",
      "country" => "",
      "street_address" => "",
      "city" => "",
      "state" => "",
      "zip_code" => ""
    }
  end

  defp demo_params do
    %{
      # Step 1: Payment Details
      "payout_currency" => "USD",
      "remittance_email" => "finance@acmesoftware.com",
      # Step 1: Bank Account
      "account_holder_name" => "Acme Software Solutions",
      "account_holder_type" => "business",
      "routing_number" => "021000021",
      "account_number" => "123456789012",
      # Step 2: Business Details
      "business_name" => "Acme Software Solutions",
      "country" => "US",
      "street_address" => "123 Innovation Drive",
      "city" => "San Francisco",
      "state" => "CA",
      "zip_code" => "94102"
    }
  end

  @impl true
  def handle_event("validate", %{"onboarding" => params}, socket) do
    # Merge new params with existing form data to preserve across steps
    existing_data = socket.assigns.form.params || %{}
    merged_params = Map.merge(existing_data, params)

    # Check if payment details are filled to show bank section
    show_bank =
      merged_params["payout_currency"] != "" and
        merged_params["remittance_email"] != "" and
        String.contains?(merged_params["remittance_email"] || "", "@")

    {:noreply,
     socket
     |> assign(:form, to_form(merged_params, as: :onboarding))
     |> assign(:show_bank_section, show_bank)}
  end

  @impl true
  def handle_event("fill_demo_data", _params, socket) do
    {:noreply,
     socket
     |> assign(:form, to_form(demo_params(), as: :onboarding))
     |> assign(:show_bank_section, true)
     |> assign(:confirmation_checked, true)}
  end

  @impl true
  def handle_event("set_bank_method", %{"method" => method}, socket) do
    {:noreply, assign(socket, :bank_setup_method, method)}
  end

  @impl true
  def handle_event("toggle_confirmation", _params, socket) do
    {:noreply, assign(socket, :confirmation_checked, !socket.assigns.confirmation_checked)}
  end

  @impl true
  def handle_event("select_flow", %{"flow" => "verification"}, socket) do
    # Navigate to the full KYC/KYB verification flow
    {:noreply, push_navigate(socket, to: ~p"/onboarding/verification")}
  end

  @impl true
  def handle_event("select_flow", %{"flow" => "eligibility"}, socket) do
    # Start the payout eligibility flow inline
    {:noreply, assign(socket, :flow, "eligibility")}
  end

  @impl true
  def handle_event("back", _params, socket) do
    current_step = socket.assigns.current_step

    socket =
      if current_step > 1 do
        assign(socket, :current_step, current_step - 1)
      else
        # Go back to welcome/selection page
        socket
        |> assign(:flow, nil)
        |> assign(:current_step, 1)
        |> assign(:show_bank_section, false)
      end

    {:noreply, socket}
  end

  @impl true
  def handle_event("continue", %{"onboarding" => params}, socket) do
    current_step = socket.assigns.current_step

    # Merge new params with existing form data to preserve across steps
    existing_data = socket.assigns.form.params || %{}
    merged_params = Map.merge(existing_data, params)

    socket =
      socket
      |> assign(:form, to_form(merged_params, as: :onboarding))
      |> assign(:current_step, current_step + 1)

    {:noreply, socket}
  end

  @impl true
  def handle_event("confirm_eligibility", %{"onboarding" => params}, socket) do
    # Merge new params with existing form data
    existing_data = socket.assigns.form.params || %{}
    merged_params = Map.merge(existing_data, params)

    # Show confirmation page
    socket =
      socket
      |> assign(:form, to_form(merged_params, as: :onboarding))
      |> assign(:completed, true)

    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.marketing flash={@flash}>
      <div class="min-h-screen bg-gray-50">
        <%!-- Header --%>
        <header class="bg-white border-b border-gray-200">
          <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex items-center justify-between h-16">
              <%!-- Logo & Entity Info --%>
              <div class="flex items-center gap-3">
                <div class="w-10 h-10 bg-blue-500 rounded-lg flex items-center justify-center">
                  <.icon name="hero-document-text" class="w-5 h-5 text-white" />
                </div>
                <div>
                  <div class="font-semibold text-gray-900">{@entity.name}</div>
                  <div class="text-sm text-gray-500">{@entity.company}</div>
                </div>
              </div>

              <%!-- Right side: Demo Mode & Progress --%>
              <div class="flex items-center gap-4">
                <%= if @demo_mode do %>
                  <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full border border-amber-300 bg-amber-50 text-amber-700 text-sm font-medium">
                    <span class="w-2 h-2 bg-amber-400 rounded-full"></span> Demo Mode
                  </span>
                <% end %>

                <%= if @flow && not @completed do %>
                  <div class="flex items-center gap-2 text-sm text-gray-600">
                    <span>Step {@current_step} of {@total_steps}</span>
                    <div class="flex gap-1">
                      <%= for step <- 1..@total_steps do %>
                        <div class={[
                          "h-2 rounded-full transition-all",
                          if(step <= @current_step, do: "w-8 bg-blue-500", else: "w-8 bg-gray-200")
                        ]}>
                        </div>
                      <% end %>
                    </div>
                  </div>
                <% end %>
              </div>
            </div>
          </div>
        </header>

        <%!-- Main Content --%>
        <main class={["mx-auto px-4 py-12", if(@flow, do: "max-w-3xl", else: "max-w-5xl")]}>
          <%= cond do %>
            <% @flow == nil -> %>
              <.welcome_page entity={@entity} />
            <% @completed -> %>
              <.confirmation_page form={@form} />
            <% true -> %>
              <%= case @current_step do %>
                <% 1 -> %>
                  <.payment_setup_step
                    form={@form}
                    demo_mode={@demo_mode}
                    show_bank_section={@show_bank_section}
                    bank_setup_method={@bank_setup_method}
                  />
                <% 2 -> %>
                  <.basic_information_step
                    form={@form}
                    confirmation_checked={@confirmation_checked}
                  />
              <% end %>
          <% end %>
        </main>
      </div>
    </Layouts.marketing>
    """
  end

  # Welcome/Selection Page
  attr :entity, :map, required: true

  defp welcome_page(assigns) do
    ~H"""
    <div class="text-center mb-12">
      <h1 class="text-3xl font-bold text-gray-900 mb-4">
        Welcome to {@entity.name}
      </h1>
      <p class="text-lg text-gray-600 max-w-2xl mx-auto">
        Complete your supplier registration to start receiving payments from {@entity.company}.
      </p>
    </div>

    <div class="grid md:grid-cols-2 gap-6 mb-12">
      <%!-- Vendor Verification Card --%>
      <div class="bg-white border border-gray-200 rounded-xl p-6 relative">
        <div class="flex items-start justify-between mb-4">
          <div class="w-12 h-12 bg-blue-100 rounded-xl flex items-center justify-center">
            <.icon name="hero-shield-check" class="w-6 h-6 text-blue-600" />
          </div>
          <span class="inline-flex items-center gap-1 text-sm text-gray-500 border border-gray-200 rounded-full px-2.5 py-1">
            <.icon name="hero-clock" class="w-4 h-4" /> ~5 min
          </span>
        </div>

        <h2 class="text-xl font-semibold text-gray-900 mb-2">Vendor Verification</h2>
        <p class="text-gray-600 mb-6">
          Complete KYC/KYB verification to become a fully verified supplier with TechCorp.
        </p>

        <div class="mb-6">
          <p class="text-sm font-medium text-gray-900 mb-3">Includes:</p>
          <ul class="space-y-2">
            <li class="flex items-center gap-2 text-sm text-gray-600">
              <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" />
              Payment & banking setup
            </li>
            <li class="flex items-center gap-2 text-sm text-gray-600">
              <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" />
              Business/Individual identity verification
            </li>
            <li class="flex items-center gap-2 text-sm text-gray-600">
              <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" />
              Document uploads (as required)
            </li>
            <li class="flex items-center gap-2 text-sm text-gray-600">
              <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" /> Compliance review
            </li>
          </ul>
        </div>

        <button
          phx-click="select_flow"
          phx-value-flow="verification"
          class={[
            "w-full inline-flex items-center justify-center gap-2 px-6 py-3",
            "bg-blue-500 text-white font-semibold rounded-lg",
            "hover:bg-blue-600 transition-colors"
          ]}
        >
          Start Verification <.icon name="hero-arrow-right" class="w-5 h-5" />
        </button>
      </div>

      <%!-- Payout Eligibility Card --%>
      <div class="bg-white border border-gray-200 border-dashed rounded-xl p-6 relative">
        <div class="flex items-start justify-between mb-4">
          <div class="w-12 h-12 bg-amber-100 rounded-xl flex items-center justify-center">
            <.icon name="hero-credit-card" class="w-6 h-6 text-amber-600" />
          </div>
          <span class="inline-flex items-center gap-1 text-sm text-gray-500 border border-gray-200 rounded-full px-2.5 py-1">
            <.icon name="hero-clock" class="w-4 h-4" /> ~2 min
          </span>
        </div>

        <h2 class="text-xl font-semibold text-gray-900 mb-2">Payout Eligibility</h2>
        <p class="text-gray-600 mb-6">
          Quick setup to confirm your payout eligibility and receive payments faster.
        </p>

        <div class="mb-6">
          <p class="text-sm font-medium text-gray-900 mb-3">Includes:</p>
          <ul class="space-y-2">
            <li class="flex items-center gap-2 text-sm text-gray-600">
              <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" />
              Payment currency selection
            </li>
            <li class="flex items-center gap-2 text-sm text-gray-600">
              <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" /> Bank account details
            </li>
            <li class="flex items-center gap-2 text-sm text-gray-600">
              <.icon name="hero-check-circle" class="w-5 h-5 text-green-500" /> Basic business info
            </li>
          </ul>
        </div>

        <button
          phx-click="select_flow"
          phx-value-flow="eligibility"
          class={[
            "w-full inline-flex items-center justify-center gap-2 px-6 py-3",
            "border border-gray-300 text-gray-700 font-semibold rounded-lg",
            "hover:bg-gray-50 transition-colors"
          ]}
        >
          Check Eligibility <.icon name="hero-arrow-right" class="w-5 h-5" />
        </button>
      </div>
    </div>

    <p class="text-center text-gray-500">
      Not sure which to choose?
      <a href="#" class="text-amber-600 hover:text-amber-700 font-medium">Contact support</a>
      for assistance.
    </p>
    """
  end

  # Step 1: Payment Setup
  attr :form, :any, required: true
  attr :demo_mode, :boolean, default: false
  attr :show_bank_section, :boolean, default: false
  attr :bank_setup_method, :string, default: "manual"

  defp payment_setup_step(assigns) do
    ~H"""
    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-gray-900">Payment Setup</h1>
      <p class="mt-2 text-gray-600">Set up your payout currency and bank details.</p>
    </div>

    <%!-- Demo Mode Banner --%>
    <%= if @demo_mode do %>
      <div class="flex items-center justify-between p-4 bg-white border border-gray-200 rounded-xl mb-6">
        <div class="flex items-center gap-3 text-gray-600">
          <.icon name="hero-information-circle" class="w-5 h-5 text-gray-400" />
          <span>Demo mode – Auto-fill sample data</span>
        </div>
        <button
          type="button"
          phx-click="fill_demo_data"
          class={[
            "px-4 py-2 border border-gray-300 rounded-lg text-gray-700 font-medium",
            "hover:bg-gray-50 transition-colors text-sm"
          ]}
        >
          Fill Demo Data
        </button>
      </div>
    <% end %>

    <.form
      for={@form}
      id="payment-form"
      phx-change="validate"
      phx-submit="continue"
    >
      <%!-- Payment Details Card --%>
      <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
        <div class="flex items-center gap-2 mb-6">
          <.icon name="hero-credit-card" class="w-5 h-5 text-gray-600" />
          <h2 class="text-lg font-semibold text-gray-900">Payment Details</h2>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Payout Currency <span class="text-red-500">*</span>
            </label>
            <div class="relative">
              <select
                name={@form[:payout_currency].name}
                id={@form[:payout_currency].id}
                class={[
                  "w-full px-4 py-3 border border-gray-300 rounded-lg",
                  "text-gray-900 bg-white appearance-none",
                  "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                  "transition-colors"
                ]}
              >
                <option value="">Select currency</option>
                <option value="USD" selected={@form[:payout_currency].value == "USD"}>
                  🇺🇸 USD
                </option>
                <option value="EUR" selected={@form[:payout_currency].value == "EUR"}>
                  🇪🇺 EUR
                </option>
                <option value="GBP" selected={@form[:payout_currency].value == "GBP"}>
                  🇬🇧 GBP
                </option>
                <option value="CAD" selected={@form[:payout_currency].value == "CAD"}>
                  🇨🇦 CAD
                </option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <.icon name="hero-chevron-down" class="w-5 h-5 text-gray-400" />
              </div>
            </div>
            <%= if @form[:payout_currency].value == "USD" do %>
              <p class="mt-2 text-sm text-gray-500">Payments to US bank accounts (USD).</p>
            <% end %>
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Remittance Email <span class="text-red-500">*</span>
            </label>
            <input
              type="email"
              name={@form[:remittance_email].name}
              id={@form[:remittance_email].id}
              value={@form[:remittance_email].value}
              placeholder="finance@company.com"
              class={[
                "w-full px-4 py-3 border border-gray-300 rounded-lg",
                "text-gray-900 placeholder-gray-400",
                "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                "transition-colors"
              ]}
            />
          </div>
        </div>
      </div>

      <%!-- Bank Account Card - Shows when Payment Details filled --%>
      <%= if @show_bank_section do %>
        <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
          <div class="flex items-center gap-2 mb-6">
            <.icon name="hero-building-library" class="w-5 h-5 text-gray-600" />
            <h2 class="text-lg font-semibold text-gray-900">Bank Account</h2>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                Account Holder Name <span class="text-red-500">*</span>
              </label>
              <input
                type="text"
                name={@form[:account_holder_name].name}
                id={@form[:account_holder_name].id}
                value={@form[:account_holder_name].value}
                placeholder="Acme Software Solutions"
                class={[
                  "w-full px-4 py-3 border border-gray-300 rounded-lg",
                  "text-gray-900 placeholder-gray-400",
                  "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                  "transition-colors"
                ]}
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                Account Holder Type <span class="text-red-500">*</span>
              </label>
              <div class="relative">
                <select
                  name={@form[:account_holder_type].name}
                  id={@form[:account_holder_type].id}
                  class={[
                    "w-full px-4 py-3 border border-gray-300 rounded-lg",
                    "text-gray-900 bg-white appearance-none",
                    "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                    "transition-colors"
                  ]}
                >
                  <option value="">Select type</option>
                  <option value="business" selected={@form[:account_holder_type].value == "business"}>
                    Business
                  </option>
                  <option
                    value="individual"
                    selected={@form[:account_holder_type].value == "individual"}
                  >
                    Individual
                  </option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <.icon name="hero-chevron-down" class="w-5 h-5 text-gray-400" />
                </div>
              </div>
            </div>
          </div>

          <%!-- Bank Setup Method --%>
          <div class="mb-6">
            <label class="block text-sm font-medium text-gray-700 mb-3">
              Bank Setup Method
            </label>
            <div class="space-y-3">
              <label class={[
                "flex items-center gap-3 p-4 border rounded-lg cursor-pointer transition-colors",
                if(@bank_setup_method == "connect",
                  do: "border-blue-500 bg-blue-50",
                  else: "border-gray-200 hover:bg-gray-50"
                )
              ]}>
                <input
                  type="radio"
                  name="bank_method"
                  value="connect"
                  checked={@bank_setup_method == "connect"}
                  phx-click="set_bank_method"
                  phx-value-method="connect"
                  class="w-5 h-5 text-blue-500 border-gray-300 focus:ring-blue-500"
                />
                <.icon name="hero-link" class="w-5 h-5 text-gray-500" />
                <span class="font-medium text-gray-900">Connect bank account</span>
                <span class="px-2 py-0.5 text-xs font-medium bg-gray-200 text-gray-600 rounded">
                  Recommended
                </span>
              </label>

              <label class={[
                "flex items-center gap-3 p-4 border rounded-lg cursor-pointer transition-colors",
                if(@bank_setup_method == "manual",
                  do: "border-blue-500 bg-blue-50",
                  else: "border-gray-200 hover:bg-gray-50"
                )
              ]}>
                <input
                  type="radio"
                  name="bank_method"
                  value="manual"
                  checked={@bank_setup_method == "manual"}
                  phx-click="set_bank_method"
                  phx-value-method="manual"
                  class="w-5 h-5 text-blue-500 border-gray-300 focus:ring-blue-500"
                />
                <.icon name="hero-pencil-square" class="w-5 h-5 text-gray-500" />
                <span class="font-medium text-gray-900">Enter manually</span>
              </label>
            </div>
          </div>

          <%!-- Manual Entry Fields --%>
          <%= if @bank_setup_method == "manual" do %>
            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">
                  Routing Number <span class="text-red-500">*</span>
                </label>
                <input
                  type="text"
                  name={@form[:routing_number].name}
                  id={@form[:routing_number].id}
                  value={@form[:routing_number].value}
                  placeholder="021000021"
                  class={[
                    "w-full px-4 py-3 border border-gray-300 rounded-lg",
                    "text-gray-900 placeholder-gray-400",
                    "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                    "transition-colors"
                  ]}
                />
              </div>

              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">
                  Account Number <span class="text-red-500">*</span>
                </label>
                <input
                  type="text"
                  name={@form[:account_number].name}
                  id={@form[:account_number].id}
                  value={@form[:account_number].value}
                  placeholder="123456789012"
                  class={[
                    "w-full px-4 py-3 border border-gray-300 rounded-lg",
                    "text-gray-900 placeholder-gray-400",
                    "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                    "transition-colors"
                  ]}
                />
              </div>
            </div>
          <% end %>
        </div>
      <% end %>

      <%!-- Navigation Buttons --%>
      <div class="flex items-center justify-between mt-8">
        <button
          type="button"
          phx-click="back"
          class={[
            "inline-flex items-center gap-2 px-5 py-2.5",
            "border border-gray-300 rounded-lg text-gray-700 font-medium",
            "hover:bg-gray-50 transition-colors"
          ]}
        >
          <.icon name="hero-arrow-left" class="w-4 h-4" /> Back
        </button>

        <button
          type="submit"
          class={[
            "inline-flex items-center gap-2 px-5 py-2.5",
            "bg-blue-500 text-white font-medium rounded-lg",
            "hover:bg-blue-600 transition-colors"
          ]}
        >
          Continue <.icon name="hero-arrow-right" class="w-4 h-4" />
        </button>
      </div>
    </.form>
    """
  end

  # Step 2: Basic Information
  attr :form, :any, required: true
  attr :confirmation_checked, :boolean, default: false

  defp basic_information_step(assigns) do
    ~H"""
    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-gray-900">Basic Information</h1>
      <p class="mt-2 text-gray-600">Tell us a bit about your business.</p>
    </div>

    <.form
      for={@form}
      id="business-form"
      phx-change="validate"
      phx-submit="confirm_eligibility"
    >
      <%!-- Business Details Card --%>
      <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
        <div class="flex items-center gap-2 mb-6">
          <.icon name="hero-building-office-2" class="w-5 h-5 text-gray-600" />
          <h2 class="text-lg font-semibold text-gray-900">Business Details</h2>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-6">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Business/Individual Name <span class="text-red-500">*</span>
            </label>
            <input
              type="text"
              name={@form[:business_name].name}
              id={@form[:business_name].id}
              value={@form[:business_name].value}
              placeholder="Acme Software Solutions"
              class={[
                "w-full px-4 py-3 border border-gray-300 rounded-lg",
                "text-gray-900 placeholder-gray-400",
                "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                "transition-colors"
              ]}
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Country <span class="text-red-500">*</span>
            </label>
            <div class="relative">
              <select
                name={@form[:country].name}
                id={@form[:country].id}
                class={[
                  "w-full px-4 py-3 border border-gray-300 rounded-lg",
                  "text-gray-900 bg-white appearance-none",
                  "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                  "transition-colors"
                ]}
              >
                <option value="">Select country</option>
                <option value="US" selected={@form[:country].value == "US"}>
                  🇺🇸 United States
                </option>
                <option value="CA" selected={@form[:country].value == "CA"}>
                  🇨🇦 Canada
                </option>
                <option value="GB" selected={@form[:country].value == "GB"}>
                  🇬🇧 United Kingdom
                </option>
                <option value="DE" selected={@form[:country].value == "DE"}>
                  🇩🇪 Germany
                </option>
                <option value="FR" selected={@form[:country].value == "FR"}>
                  🇫🇷 France
                </option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <.icon name="hero-chevron-down" class="w-5 h-5 text-gray-400" />
              </div>
            </div>
          </div>
        </div>

        <%!-- Business Address --%>
        <div class="border-t border-gray-200 pt-6">
          <h3 class="text-sm font-medium text-gray-900 mb-4">Business Address</h3>

          <div class="space-y-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                Street Address <span class="text-red-500">*</span>
              </label>
              <input
                type="text"
                name={@form[:street_address].name}
                id={@form[:street_address].id}
                value={@form[:street_address].value}
                placeholder="123 Innovation Drive"
                class={[
                  "w-full px-4 py-3 border border-gray-300 rounded-lg",
                  "text-gray-900 placeholder-gray-400",
                  "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                  "transition-colors"
                ]}
              />
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">
                  City <span class="text-red-500">*</span>
                </label>
                <input
                  type="text"
                  name={@form[:city].name}
                  id={@form[:city].id}
                  value={@form[:city].value}
                  placeholder="San Francisco"
                  class={[
                    "w-full px-4 py-3 border border-gray-300 rounded-lg",
                    "text-gray-900 placeholder-gray-400",
                    "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                    "transition-colors"
                  ]}
                />
              </div>

              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">
                  State
                </label>
                <input
                  type="text"
                  name={@form[:state].name}
                  id={@form[:state].id}
                  value={@form[:state].value}
                  placeholder="CA"
                  class={[
                    "w-full px-4 py-3 border border-gray-300 rounded-lg",
                    "text-gray-900 placeholder-gray-400",
                    "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                    "transition-colors"
                  ]}
                />
              </div>
            </div>

            <div class="md:w-1/2">
              <label class="block text-sm font-medium text-gray-700 mb-2">
                ZIP Code <span class="text-red-500">*</span>
              </label>
              <input
                type="text"
                name={@form[:zip_code].name}
                id={@form[:zip_code].id}
                value={@form[:zip_code].value}
                placeholder="94102"
                class={[
                  "w-full px-4 py-3 border border-gray-300 rounded-lg",
                  "text-gray-900 placeholder-gray-400",
                  "focus:ring-2 focus:ring-blue-500 focus:border-blue-500",
                  "transition-colors"
                ]}
              />
            </div>
          </div>
        </div>
      </div>

      <%!-- Confirmation Checkbox --%>
      <div class="bg-white border border-gray-200 rounded-xl p-4 mb-6">
        <label class="flex items-start gap-3 cursor-pointer">
          <input
            type="checkbox"
            name="confirmation"
            checked={@confirmation_checked}
            phx-click="toggle_confirmation"
            class="mt-0.5 w-5 h-5 text-blue-500 border-gray-300 rounded focus:ring-blue-500"
          />
          <span class="text-gray-700">
            I confirm the payout details are correct and belong to the account holder listed above.
            <span class="text-red-500">*</span>
          </span>
        </label>
      </div>

      <%!-- Navigation Buttons --%>
      <div class="flex items-center justify-between">
        <button
          type="button"
          phx-click="back"
          class={[
            "inline-flex items-center gap-2 px-5 py-2.5",
            "border border-gray-300 rounded-lg text-gray-700 font-medium",
            "hover:bg-gray-50 transition-colors"
          ]}
        >
          <.icon name="hero-arrow-left" class="w-4 h-4" /> Back
        </button>

        <button
          type="submit"
          disabled={not @confirmation_checked}
          class={[
            "inline-flex items-center gap-2 px-5 py-2.5",
            "font-medium rounded-lg transition-colors",
            if(@confirmation_checked,
              do: "bg-blue-500 text-white hover:bg-blue-600",
              else: "bg-blue-300 text-white cursor-not-allowed"
            )
          ]}
        >
          Confirm Eligibility <.icon name="hero-check-circle" class="w-5 h-5" />
        </button>
      </div>
    </.form>
    """
  end

  # Confirmation Page
  attr :form, :any, required: true

  defp confirmation_page(assigns) do
    ~H"""
    <div class="text-center">
      <%!-- Success Icon --%>
      <div class="mx-auto w-20 h-20 bg-green-100 rounded-full flex items-center justify-center mb-6">
        <.icon name="hero-check" class="w-10 h-10 text-green-600" />
      </div>

      <h1 class="text-2xl font-bold text-gray-900 mb-3">Payout Eligibility Confirmed!</h1>
      <p class="text-gray-600 max-w-md mx-auto mb-8">
        Your basic payout information has been submitted. You're eligible to receive payments in {@form[
          :payout_currency
        ].value || "USD"}.
      </p>

      <%!-- Summary Card --%>
      <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6 text-left max-w-md mx-auto">
        <div class="space-y-4">
          <div class="flex justify-between">
            <span class="text-gray-500">Business</span>
            <span class="font-medium text-gray-900">{@form[:business_name].value}</span>
          </div>
          <div class="flex justify-between">
            <span class="text-gray-500">Currency</span>
            <span class="font-medium text-gray-900">{@form[:payout_currency].value}</span>
          </div>
          <div class="flex justify-between">
            <span class="text-gray-500">Email</span>
            <span class="font-medium text-gray-900">{@form[:remittance_email].value}</span>
          </div>
        </div>
      </div>

      <%!-- Info Banner --%>
      <div class="bg-white border border-gray-200 rounded-xl p-4 mb-8 max-w-md mx-auto">
        <div class="flex items-start gap-3 text-left">
          <.icon name="hero-information-circle" class="w-5 h-5 text-gray-400 mt-0.5 shrink-0" />
          <p class="text-gray-600 text-sm">
            For full verification and higher payout limits, complete the Vendor Verification flow.
          </p>
        </div>
      </div>

      <%!-- Back to Portal Button --%>
      <.link
        navigate={~p"/"}
        class={[
          "inline-flex items-center justify-center px-6 py-3",
          "border border-gray-300 rounded-lg text-gray-700 font-medium",
          "hover:bg-gray-50 transition-colors"
        ]}
      >
        Back to Portal Home
      </.link>
    </div>
    """
  end
end
