defmodule VendorPortalWeb.VerificationLive do
  @moduledoc """
  The vendor verification flow for KYC/KYB compliance.
  Multi-step form: Step 1 - Payment details, Step 2 - Identity, Step 3-4 - Additional verification.
  """
  use VendorPortalWeb, :live_view

  @currencies [
    %{code: "USD", name: "US Dollar", flag: "🇺🇸"},
    %{code: "EUR", name: "Euro", flag: "🇪🇺"},
    %{code: "GBP", name: "British Pound", flag: "🇬🇧"},
    %{code: "CAD", name: "Canadian Dollar", flag: "🇨🇦"}
  ]

  @countries [
    "United States",
    "United Kingdom",
    "Canada",
    "Germany",
    "France",
    "Australia",
    "Netherlands",
    "Ireland",
    "Singapore",
    "Japan"
  ]

  @legal_structures [
    "Corporation (C-Corp)",
    "Limited Liability Company (LLC)",
    "Partnership",
    "Sole Proprietorship",
    "Limited Partnership (LP)",
    "S Corporation",
    "Non-Profit Organization"
  ]

  @account_types ["Checking", "Savings"]
  @holder_types ["Business", "Individual"]
  @id_types ["Passport", "Driver's License", "National ID", "State ID"]

  @impl true
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:current_step, 1)
      |> assign(:total_steps, 4)
      |> assign(:currencies, @currencies)
      |> assign(:countries, @countries)
      |> assign(:legal_structures, @legal_structures)
      |> assign(:account_types, @account_types)
      |> assign(:holder_types, @holder_types)
      |> assign(:id_types, @id_types)
      |> assign(:form_data, initial_form_data())
      |> assign(:show_bank_section, false)
      |> assign(:currency_dropdown_open, false)
      |> assign(:submitted, false)
      |> assign(:reference_number, nil)

    {:ok, socket}
  end

  defp initial_form_data do
    %{
      # Step 1 fields
      currency: nil,
      emails: [""],
      payment_reference: "",
      account_holder_name: "",
      account_holder_type: nil,
      bank_method: nil,
      routing_number: "",
      account_number: "",
      account_type: nil,
      # Step 2 fields
      entity_type: "business",
      legal_entity_name: "",
      country_of_registration: nil,
      legal_structure: nil,
      street_address: "",
      city: "",
      state_province: "",
      postal_code: "",
      address_country: nil,
      tax_id: "",
      vat_id: "",
      business_reg_number: "",
      confirm_accuracy: false,
      # Step 2 Individual fields
      individual_full_name: "",
      individual_dob: "",
      individual_street_address: "",
      individual_city: "",
      individual_state: "",
      individual_postal_code: "",
      individual_country: nil,
      individual_id_type: nil,
      individual_id_number: "",
      # Step 3 fields
      government_id_uploaded: false,
      government_id_filename: nil,
      tax_certificate_uploaded: false,
      tax_certificate_filename: nil,
      # Step 4 fields
      confirm_payout: false
    }
  end

  # Step 1 Events
  @impl true
  def handle_event("select_currency", %{"code" => code}, socket) do
    form_data = Map.put(socket.assigns.form_data, :currency, code)

    socket =
      socket
      |> assign(:form_data, form_data)
      |> assign(:currency_dropdown_open, false)
      |> maybe_show_bank_section()

    {:noreply, socket}
  end

  @impl true
  def handle_event("toggle_currency_dropdown", _, socket) do
    {:noreply, assign(socket, :currency_dropdown_open, !socket.assigns.currency_dropdown_open)}
  end

  @impl true
  def handle_event("close_currency_dropdown", _, socket) do
    {:noreply, assign(socket, :currency_dropdown_open, false)}
  end

  @impl true
  def handle_event("update_email", %{"index" => index, "value" => value}, socket) do
    index = String.to_integer(index)
    emails = List.replace_at(socket.assigns.form_data.emails, index, value)
    form_data = Map.put(socket.assigns.form_data, :emails, emails)

    socket =
      socket
      |> assign(:form_data, form_data)
      |> maybe_show_bank_section()

    {:noreply, socket}
  end

  @impl true
  def handle_event("add_email", _, socket) do
    emails = socket.assigns.form_data.emails ++ [""]
    form_data = Map.put(socket.assigns.form_data, :emails, emails)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("remove_email", %{"index" => index}, socket) do
    index = String.to_integer(index)
    emails = List.delete_at(socket.assigns.form_data.emails, index)
    emails = if emails == [], do: [""], else: emails
    form_data = Map.put(socket.assigns.form_data, :emails, emails)

    socket =
      socket
      |> assign(:form_data, form_data)
      |> maybe_show_bank_section()

    {:noreply, socket}
  end

  @impl true
  def handle_event("update_field", %{"field" => field, "value" => value}, socket) do
    form_data = Map.put(socket.assigns.form_data, String.to_existing_atom(field), value)

    socket =
      socket
      |> assign(:form_data, form_data)
      |> maybe_show_bank_section()

    {:noreply, socket}
  end

  @impl true
  def handle_event("select_bank_method", %{"method" => method}, socket) do
    form_data = Map.put(socket.assigns.form_data, :bank_method, method)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("select_holder_type", %{"holder_type" => type}, socket) do
    form_data = Map.put(socket.assigns.form_data, :account_holder_type, type)

    socket =
      socket
      |> assign(:form_data, form_data)
      |> maybe_show_bank_section()

    {:noreply, socket}
  end

  @impl true
  def handle_event("select_account_type", %{"account_type" => type}, socket) do
    form_data = Map.put(socket.assigns.form_data, :account_type, type)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  # Step 2 Events
  @impl true
  def handle_event("select_entity_type", %{"type" => type}, socket) do
    form_data = Map.put(socket.assigns.form_data, :entity_type, type)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event(
        "select_country_of_registration",
        %{"country_of_registration" => value},
        socket
      ) do
    form_data = Map.put(socket.assigns.form_data, :country_of_registration, value)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("select_address_country", %{"address_country" => value}, socket) do
    form_data = Map.put(socket.assigns.form_data, :address_country, value)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("select_individual_country", %{"individual_country" => value}, socket) do
    form_data = Map.put(socket.assigns.form_data, :individual_country, value)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("select_id_type", %{"individual_id_type" => value}, socket) do
    form_data = Map.put(socket.assigns.form_data, :individual_id_type, value)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("select_legal_structure", %{"legal_structure" => value}, socket) do
    form_data = Map.put(socket.assigns.form_data, :legal_structure, value)
    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("toggle_confirm", _, socket) do
    form_data =
      Map.put(
        socket.assigns.form_data,
        :confirm_accuracy,
        !socket.assigns.form_data.confirm_accuracy
      )

    {:noreply, assign(socket, :form_data, form_data)}
  end

  # Step 3 - Document upload simulation
  @impl true
  def handle_event("simulate_upload", %{"type" => "government_id"}, socket) do
    form_data =
      socket.assigns.form_data
      |> Map.put(:government_id_uploaded, true)
      |> Map.put(:government_id_filename, "government_id_#{:rand.uniform(9999)}.pdf")

    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("simulate_upload", %{"type" => "tax_certificate"}, socket) do
    form_data =
      socket.assigns.form_data
      |> Map.put(:tax_certificate_uploaded, true)
      |> Map.put(:tax_certificate_filename, "tax_certificate_#{:rand.uniform(9999)}.pdf")

    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("remove_upload", %{"type" => "government_id"}, socket) do
    form_data =
      socket.assigns.form_data
      |> Map.put(:government_id_uploaded, false)
      |> Map.put(:government_id_filename, nil)

    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("remove_upload", %{"type" => "tax_certificate"}, socket) do
    form_data =
      socket.assigns.form_data
      |> Map.put(:tax_certificate_uploaded, false)
      |> Map.put(:tax_certificate_filename, nil)

    {:noreply, assign(socket, :form_data, form_data)}
  end

  # Step 4 events
  @impl true
  def handle_event("toggle_confirm_payout", _, socket) do
    form_data =
      Map.put(
        socket.assigns.form_data,
        :confirm_payout,
        !socket.assigns.form_data.confirm_payout
      )

    {:noreply, assign(socket, :form_data, form_data)}
  end

  @impl true
  def handle_event("go_to_step", %{"step" => step}, socket) do
    {:noreply, assign(socket, :current_step, String.to_integer(step))}
  end

  @impl true
  def handle_event("submit_verification", _, socket) do
    # Generate a reference number
    reference = generate_reference_number()

    {:noreply,
     socket
     |> assign(:submitted, true)
     |> assign(:reference_number, reference)}
  end

  # Demo Data
  @impl true
  def handle_event("fill_demo_data", _, socket) do
    form_data =
      case socket.assigns.current_step do
        1 ->
          Map.merge(socket.assigns.form_data, %{
            currency: "USD",
            emails: ["finance@acmesoftware.com", "ap@acmesoftware.com"],
            payment_reference: "PO# or Invoice reference",
            account_holder_name: "Acme Software Solutions",
            account_holder_type: "Business",
            bank_method: "manual",
            routing_number: "021000021",
            account_number: "123456789012",
            account_type: "Checking"
          })

        2 ->
          # Demo data depends on entity type
          if socket.assigns.form_data.entity_type == "individual" do
            Map.merge(socket.assigns.form_data, %{
              individual_full_name: "Sarah Johnson",
              individual_dob: "1985-06-15",
              individual_street_address: "456 Oak Street",
              individual_city: "San Francisco",
              individual_state: "California",
              individual_postal_code: "94103",
              individual_country: "United States",
              individual_id_type: "Driver's License",
              individual_id_number: "D1234567",
              confirm_accuracy: true
            })
          else
            Map.merge(socket.assigns.form_data, %{
              entity_type: "business",
              legal_entity_name: "Acme Software Solutions Ltd",
              country_of_registration: "United States",
              legal_structure: "Limited Liability Company (LLC)",
              street_address: "123 Business Street",
              city: "San Francisco",
              state_province: "California",
              postal_code: "94102",
              address_country: "United States",
              tax_id: "12-3456789",
              vat_id: "",
              business_reg_number: "12345678",
              confirm_accuracy: true
            })
          end

        3 ->
          Map.merge(socket.assigns.form_data, %{
            government_id_uploaded: true,
            government_id_filename: "passport_scan.pdf",
            tax_certificate_uploaded: true,
            tax_certificate_filename: "w9_form.pdf"
          })

        _ ->
          socket.assigns.form_data
      end

    socket =
      socket
      |> assign(:form_data, form_data)
      |> assign(:show_bank_section, socket.assigns.current_step == 1)

    {:noreply, socket}
  end

  # Navigation
  @impl true
  def handle_event("continue", _, socket) do
    current_step = socket.assigns.current_step

    if current_step < socket.assigns.total_steps do
      {:noreply, assign(socket, :current_step, current_step + 1)}
    else
      {:noreply, push_navigate(socket, to: ~p"/onboarding")}
    end
  end

  @impl true
  def handle_event("back", _, socket) do
    current_step = socket.assigns.current_step

    if current_step > 1 do
      {:noreply, assign(socket, :current_step, current_step - 1)}
    else
      {:noreply, push_navigate(socket, to: ~p"/onboarding")}
    end
  end

  defp maybe_show_bank_section(socket) do
    form_data = socket.assigns.form_data
    has_currency = form_data.currency != nil
    has_email = Enum.any?(form_data.emails, &(String.trim(&1) != ""))
    assign(socket, :show_bank_section, has_currency && has_email)
  end

  defp get_selected_currency(currencies, code) do
    Enum.find(currencies, fn c -> c.code == code end)
  end

  defp generate_reference_number do
    chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    suffix = for _ <- 1..8, into: "", do: <<Enum.random(String.to_charlist(chars))>>
    "TC-#{suffix}"
  end

  defp has_identifier?(form_data) do
    String.trim(form_data.tax_id) != "" ||
      String.trim(form_data.vat_id) != "" ||
      String.trim(form_data.business_reg_number) != ""
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.marketing flash={@flash}>
      <%= if @submitted do %>
        <.submission_complete
          form_data={@form_data}
          currencies={@currencies}
          reference_number={@reference_number}
        />
      <% else %>
        <div class="min-h-screen bg-gray-50">
          <%!-- Header --%>
          <.page_header current_step={@current_step} total_steps={@total_steps} />

          <%!-- Blue accent line --%>
          <div class="h-1 bg-gradient-to-r from-blue-500 to-blue-400"></div>

          <%!-- Main Content --%>
          <main class="max-w-2xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
            <%= case @current_step do %>
              <% 1 -> %>
                <.step_1
                  form_data={@form_data}
                  currencies={@currencies}
                  currency_dropdown_open={@currency_dropdown_open}
                  show_bank_section={@show_bank_section}
                  holder_types={@holder_types}
                  account_types={@account_types}
                />
              <% 2 -> %>
                <.step_2
                  form_data={@form_data}
                  countries={@countries}
                  legal_structures={@legal_structures}
                  id_types={@id_types}
                />
              <% 3 -> %>
                <.step_3 form_data={@form_data} />
              <% 4 -> %>
                <.step_4 form_data={@form_data} currencies={@currencies} />
              <% _ -> %>
                <.step_placeholder current_step={@current_step} />
            <% end %>

            <%!-- Navigation Buttons --%>
            <div class="flex items-center justify-between pt-6">
              <button
                type="button"
                phx-click="back"
                class="inline-flex items-center gap-2 px-6 py-3 border border-gray-300 rounded-lg text-gray-700 font-medium hover:bg-gray-50 transition-colors"
              >
                <.icon name="hero-arrow-left" class="w-5 h-5" /> Back
              </button>

              <%= if @current_step == 4 do %>
                <button
                  type="button"
                  phx-click="submit_verification"
                  class="inline-flex items-center gap-2 px-8 py-3 rounded-lg font-semibold transition-colors bg-blue-500 text-white hover:bg-blue-600"
                >
                  Submit for Verification
                </button>
              <% else %>
                <button
                  type="button"
                  phx-click="continue"
                  class="inline-flex items-center gap-2 px-8 py-3 rounded-lg font-semibold transition-colors bg-blue-500 text-white hover:bg-blue-600"
                >
                  Continue <.icon name="hero-arrow-right" class="w-5 h-5" />
                </button>
              <% end %>
            </div>
          </main>
        </div>
      <% end %>
    </Layouts.marketing>
    """
  end

  # Header Component
  defp page_header(assigns) do
    ~H"""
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

          <div class="flex items-center gap-4">
            <div class="flex items-center gap-2 px-3 py-1.5 border border-amber-300 rounded-full text-amber-600 text-sm font-medium">
              <.icon name="hero-clock" class="w-4 h-4" /> Demo Mode
            </div>
            <div class="flex items-center gap-2 text-sm text-gray-500">
              <span>Step {@current_step} of {@total_steps}</span>
              <div class="flex gap-1">
                <%= for step <- 1..@total_steps do %>
                  <div class={[
                    "h-1.5 rounded-full transition-all",
                    if(step == 1, do: "w-8", else: "w-6"),
                    if(step <= @current_step, do: "bg-blue-500", else: "bg-gray-200")
                  ]}>
                  </div>
                <% end %>
              </div>
            </div>
          </div>
        </div>
      </div>
    </header>
    """
  end

  # Step 1: Payment Details
  defp step_1(assigns) do
    ~H"""
    <%!-- Page Title --%>
    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-gray-900 mb-2">
        Where should we send your payments?
      </h1>
      <p class="text-gray-500">
        This takes ~2 minutes. We'll only request extra verification if required.
      </p>
    </div>

    <%!-- Demo Mode Banner --%>
    <.demo_banner />

    <%!-- Remittance Currency Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <div class="flex items-center gap-2 mb-4">
        <.icon name="hero-credit-card" class="w-5 h-5 text-gray-700" />
        <h2 class="text-lg font-semibold text-gray-900">Remittance Currency</h2>
      </div>

      <div class="mb-4">
        <label class="block text-sm font-medium text-gray-700 mb-2">
          Select your payment currency <span class="text-red-500">*</span>
        </label>

        <div class="relative" phx-click-away="close_currency_dropdown">
          <button
            type="button"
            phx-click="toggle_currency_dropdown"
            class={[
              "w-full flex items-center justify-between px-4 py-3 border rounded-lg text-left",
              "hover:border-gray-400 transition-colors",
              if(@currency_dropdown_open,
                do: "border-blue-500 ring-2 ring-blue-100",
                else: "border-gray-300"
              )
            ]}
          >
            <%= if @form_data.currency do %>
              <% currency = get_selected_currency(@currencies, @form_data.currency) %>
              <span class="flex items-center gap-2">
                <span>{currency.flag}</span>
                <span>{currency.code} – {currency.name}</span>
              </span>
            <% else %>
              <span class="text-gray-400">Choose currency</span>
            <% end %>
            <.icon
              name="hero-chevron-down"
              class={
                if(@currency_dropdown_open,
                  do: "w-5 h-5 text-gray-400 transition-transform rotate-180",
                  else: "w-5 h-5 text-gray-400 transition-transform"
                )
              }
            />
          </button>

          <div
            :if={@currency_dropdown_open}
            class="absolute z-10 w-full mt-1 bg-white border border-gray-200 rounded-lg shadow-lg overflow-hidden"
          >
            <%= for currency <- @currencies do %>
              <button
                type="button"
                phx-click="select_currency"
                phx-value-code={currency.code}
                class={[
                  "w-full flex items-center gap-2 px-4 py-3 text-left hover:bg-blue-50 transition-colors",
                  @form_data.currency == currency.code && "bg-blue-100"
                ]}
              >
                <span>{currency.flag}</span>
                <span>{currency.code} – {currency.name}</span>
              </button>
            <% end %>
          </div>
        </div>
      </div>
    </div>

    <%!-- Remittance Details Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <h2 class="text-lg font-semibold text-gray-900 mb-4">Remittance Details</h2>

      <div class="mb-4">
        <div class="flex items-center justify-between mb-2">
          <label class="block text-sm font-medium text-gray-700">
            Remittance Email(s) <span class="text-red-500">*</span>
          </label>
          <button
            type="button"
            phx-click="add_email"
            class="flex items-center gap-1 text-sm text-gray-600 hover:text-gray-900"
          >
            <.icon name="hero-plus" class="w-4 h-4" /> Add another
          </button>
        </div>

        <div class="space-y-3">
          <%= for {email, index} <- Enum.with_index(@form_data.emails) do %>
            <div class="relative">
              <input
                type="email"
                value={email}
                placeholder="accounts@company.com"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors pr-10"
                id={"email-#{index}"}
                phx-hook="EmailInput"
                data-index={index}
              />
              <button
                :if={length(@form_data.emails) > 1}
                type="button"
                phx-click="remove_email"
                phx-value-index={index}
                class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
              >
                <.icon name="hero-x-mark" class="w-5 h-5" />
              </button>
            </div>
          <% end %>
        </div>
      </div>

      <div>
        <label class="block text-sm font-medium text-gray-700 mb-2">
          Payment Reference Note (optional)
        </label>
        <input
          type="text"
          value={@form_data.payment_reference}
          placeholder="Add invoice number or reference details for remittance"
          class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
          id="payment-reference"
          phx-hook="TextInput"
          data-field="payment_reference"
        />
      </div>
    </div>

    <%!-- Bank Account Setup Card --%>
    <div :if={@show_bank_section} class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <div class="flex items-center gap-2 mb-6">
        <.icon name="hero-building-library" class="w-5 h-5 text-gray-700" />
        <h2 class="text-lg font-semibold text-gray-900">Bank Account Setup</h2>
      </div>

      <div class="grid md:grid-cols-2 gap-4 mb-6">
        <div>
          <label class="block text-sm font-medium text-gray-700 mb-2">
            Account Holder Name <span class="text-red-500">*</span>
          </label>
          <input
            type="text"
            value={@form_data.account_holder_name}
            placeholder="Acme Software Solutions"
            class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
            id="account-holder-name"
            phx-hook="TextInput"
            data-field="account_holder_name"
          />
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700 mb-2">
            Account Holder Type <span class="text-red-500">*</span>
          </label>
          <div class="relative">
            <select
              phx-change="select_holder_type"
              name="holder_type"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors appearance-none bg-white"
            >
              <option value="" disabled selected={@form_data.account_holder_type == nil}>
                Select type
              </option>
              <%= for type <- @holder_types do %>
                <option value={type} selected={@form_data.account_holder_type == type}>
                  {type}
                </option>
              <% end %>
            </select>
            <.icon
              name="hero-chevron-down"
              class="w-5 h-5 text-gray-400 absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none"
            />
          </div>
        </div>
      </div>

      <div class="mb-6">
        <p class="text-sm font-medium text-gray-700 mb-3">
          How would you like to add your bank account?
        </p>

        <div class="space-y-3">
          <button
            type="button"
            phx-click="select_bank_method"
            phx-value-method="plaid"
            class={[
              "w-full p-4 border rounded-xl text-left transition-all",
              if(@form_data.bank_method == "plaid",
                do: "border-blue-500 bg-blue-50 ring-2 ring-blue-100",
                else: "border-gray-300 hover:border-gray-400"
              )
            ]}
          >
            <div class="flex items-start gap-3">
              <div class={[
                "w-5 h-5 rounded-full border-2 flex items-center justify-center mt-0.5",
                if(@form_data.bank_method == "plaid", do: "border-blue-500", else: "border-gray-300")
              ]}>
                <div
                  :if={@form_data.bank_method == "plaid"}
                  class="w-2.5 h-2.5 rounded-full bg-blue-500"
                >
                </div>
              </div>
              <div class="flex-1">
                <div class="flex items-center gap-2">
                  <.icon name="hero-link" class="w-4 h-4 text-gray-600" />
                  <span class="font-medium text-gray-900">Connect bank account</span>
                  <span class="px-2 py-0.5 bg-gray-100 text-gray-600 text-xs font-medium rounded">
                    Recommended
                  </span>
                </div>
                <p class="text-sm text-gray-500 mt-1">Securely link your bank via Plaid</p>
              </div>
            </div>
          </button>

          <button
            type="button"
            phx-click="select_bank_method"
            phx-value-method="manual"
            class={[
              "w-full p-4 border rounded-xl text-left transition-all",
              if(@form_data.bank_method == "manual",
                do: "border-blue-500 bg-blue-50 ring-2 ring-blue-100",
                else: "border-gray-300 hover:border-gray-400"
              )
            ]}
          >
            <div class="flex items-start gap-3">
              <div class={[
                "w-5 h-5 rounded-full border-2 flex items-center justify-center mt-0.5",
                if(@form_data.bank_method == "manual", do: "border-blue-500", else: "border-gray-300")
              ]}>
                <div
                  :if={@form_data.bank_method == "manual"}
                  class="w-2.5 h-2.5 rounded-full bg-blue-500"
                >
                </div>
              </div>
              <div class="flex-1">
                <div class="flex items-center gap-2">
                  <.icon name="hero-document-text" class="w-4 h-4 text-gray-600" />
                  <span class="font-medium text-gray-900">Enter bank details manually</span>
                </div>
                <p class="text-sm text-gray-500 mt-1">Input your banking information directly</p>
              </div>
            </div>
          </button>
        </div>
      </div>

      <div :if={@form_data.bank_method == "manual"} class="space-y-4">
        <div class="grid md:grid-cols-2 gap-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Routing Number (ABA) <span class="text-red-500">*</span>
            </label>
            <input
              type="text"
              value={@form_data.routing_number}
              placeholder="021000021"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="routing-number"
              phx-hook="TextInput"
              data-field="routing_number"
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Account Number <span class="text-red-500">*</span>
            </label>
            <input
              type="text"
              value={@form_data.account_number}
              placeholder="123456789012"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="account-number"
              phx-hook="TextInput"
              data-field="account_number"
            />
          </div>
        </div>

        <div class="w-full md:w-1/2">
          <label class="block text-sm font-medium text-gray-700 mb-2">
            Account Type <span class="text-red-500">*</span>
          </label>
          <div class="relative">
            <select
              phx-change="select_account_type"
              name="account_type"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors appearance-none bg-white"
            >
              <option value="" disabled selected={@form_data.account_type == nil}>
                Select type
              </option>
              <%= for type <- @account_types do %>
                <option value={type} selected={@form_data.account_type == type}>
                  {type}
                </option>
              <% end %>
            </select>
            <.icon
              name="hero-chevron-down"
              class="w-5 h-5 text-gray-400 absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none"
            />
          </div>
        </div>
      </div>
    </div>
    """
  end

  # Step 2: Identity Confirmation
  defp step_2(assigns) do
    ~H"""
    <%!-- Page Title --%>
    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-gray-900 mb-2">Confirm your identity</h1>
      <p class="text-gray-500">
        We use this information to verify payment eligibility and prevent fraud.
      </p>
    </div>

    <%!-- Demo Mode Banner --%>
    <.demo_banner />

    <%!-- Entity Type Selection --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <h2 class="text-lg font-semibold text-gray-900 mb-4">Are you a business or individual?</h2>

      <div class="grid grid-cols-2 gap-4">
        <button
          type="button"
          phx-click="select_entity_type"
          phx-value-type="business"
          class={[
            "p-4 border rounded-xl text-left transition-all flex items-center gap-3",
            if(@form_data.entity_type == "business",
              do: "border-blue-500 bg-blue-50 ring-2 ring-blue-100",
              else: "border-gray-300 hover:border-gray-400"
            )
          ]}
        >
          <div class={[
            "w-5 h-5 rounded-full border-2 flex items-center justify-center",
            if(@form_data.entity_type == "business", do: "border-blue-500", else: "border-gray-300")
          ]}>
            <div
              :if={@form_data.entity_type == "business"}
              class="w-2.5 h-2.5 rounded-full bg-blue-500"
            >
            </div>
          </div>
          <.icon name="hero-building-office-2" class="w-5 h-5 text-gray-600" />
          <span class="font-medium text-gray-900">Business</span>
        </button>

        <button
          type="button"
          phx-click="select_entity_type"
          phx-value-type="individual"
          class={[
            "p-4 border rounded-xl text-left transition-all flex items-center gap-3",
            if(@form_data.entity_type == "individual",
              do: "border-blue-500 bg-blue-50 ring-2 ring-blue-100",
              else: "border-gray-300 hover:border-gray-400"
            )
          ]}
        >
          <div class={[
            "w-5 h-5 rounded-full border-2 flex items-center justify-center",
            if(@form_data.entity_type == "individual", do: "border-blue-500", else: "border-gray-300")
          ]}>
            <div
              :if={@form_data.entity_type == "individual"}
              class="w-2.5 h-2.5 rounded-full bg-blue-500"
            >
            </div>
          </div>
          <.icon name="hero-user" class="w-5 h-5 text-gray-600" />
          <span class="font-medium text-gray-900">Individual</span>
        </button>
      </div>
    </div>

    <%!-- Business Information Card --%>
    <div
      :if={@form_data.entity_type == "business"}
      class="bg-white border border-gray-200 rounded-xl p-6 mb-6"
    >
      <div class="flex items-center gap-2 mb-6">
        <.icon name="hero-building-office-2" class="w-5 h-5 text-gray-700" />
        <h2 class="text-lg font-semibold text-gray-900">
          Business Information (KYB - Know Your Business)
        </h2>
      </div>

      <%!-- Legal Entity Name --%>
      <div class="mb-4">
        <label class="block text-sm font-medium text-gray-700 mb-2">
          Legal Entity Name <span class="text-red-500">*</span>
        </label>
        <input
          type="text"
          value={@form_data.legal_entity_name}
          placeholder="Acme Software Solutions Ltd"
          class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
          id="legal-entity-name"
          phx-hook="TextInput"
          data-field="legal_entity_name"
        />
      </div>

      <%!-- Country & Legal Structure --%>
      <div class="grid md:grid-cols-2 gap-4 mb-6">
        <div>
          <label class="block text-sm font-medium text-gray-700 mb-2">
            Country of Registration <span class="text-red-500">*</span>
          </label>
          <div class="relative">
            <select
              phx-change="select_country_of_registration"
              name="country_of_registration"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors appearance-none bg-white"
            >
              <option value="" disabled selected={@form_data.country_of_registration == nil}>
                Select country
              </option>
              <%= for country <- @countries do %>
                <option value={country} selected={@form_data.country_of_registration == country}>
                  {country}
                </option>
              <% end %>
            </select>
            <.icon
              name="hero-chevron-down"
              class="w-5 h-5 text-gray-400 absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none"
            />
          </div>
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700 mb-2">
            Legal Structure <span class="text-red-500">*</span>
          </label>
          <div class="relative">
            <select
              phx-change="select_legal_structure"
              name="legal_structure"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors appearance-none bg-white"
            >
              <option value="" disabled selected={@form_data.legal_structure == nil}>
                Select structure
              </option>
              <%= for structure <- @legal_structures do %>
                <option value={structure} selected={@form_data.legal_structure == structure}>
                  {structure}
                </option>
              <% end %>
            </select>
            <.icon
              name="hero-chevron-down"
              class="w-5 h-5 text-gray-400 absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none"
            />
          </div>
        </div>
      </div>

      <%!-- Business Address --%>
      <div class="border-t border-gray-200 pt-6 mb-6">
        <h3 class="text-base font-semibold text-gray-900 mb-4">Business Address</h3>

        <div class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Street Address <span class="text-red-500">*</span>
            </label>
            <input
              type="text"
              value={@form_data.street_address}
              placeholder="123 Business Street"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="street-address"
              phx-hook="TextInput"
              data-field="street_address"
            />
          </div>

          <div class="grid md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                City <span class="text-red-500">*</span>
              </label>
              <input
                type="text"
                value={@form_data.city}
                placeholder="San Francisco"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
                id="city"
                phx-hook="TextInput"
                data-field="city"
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">State/Province</label>
              <input
                type="text"
                value={@form_data.state_province}
                placeholder="California"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
                id="state-province"
                phx-hook="TextInput"
                data-field="state_province"
              />
            </div>
          </div>

          <div class="grid md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                Postal Code <span class="text-red-500">*</span>
              </label>
              <input
                type="text"
                value={@form_data.postal_code}
                placeholder="94102"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
                id="postal-code"
                phx-hook="TextInput"
                data-field="postal_code"
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                Country <span class="text-red-500">*</span>
              </label>
              <div class="relative">
                <select
                  phx-change="select_address_country"
                  name="address_country"
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors appearance-none bg-white"
                >
                  <option value="" disabled selected={@form_data.address_country == nil}>
                    Select country
                  </option>
                  <%= for country <- @countries do %>
                    <option value={country} selected={@form_data.address_country == country}>
                      {country}
                    </option>
                  <% end %>
                </select>
                <.icon
                  name="hero-chevron-down"
                  class="w-5 h-5 text-gray-400 absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none"
                />
              </div>
            </div>
          </div>
        </div>
      </div>

      <%!-- Identity Numbers --%>
      <div class="border-t border-gray-200 pt-6">
        <div class="mb-4">
          <h3 class="text-base font-semibold text-gray-900">Identity Numbers</h3>
          <p class="text-sm text-gray-500">At least one identifier is required</p>
        </div>

        <div class="grid md:grid-cols-3 gap-4 mb-2">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Tax ID / EIN</label>
            <input
              type="text"
              value={@form_data.tax_id}
              placeholder="12-3456789"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="tax-id"
              phx-hook="TextInput"
              data-field="tax_id"
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">VAT ID</label>
            <input
              type="text"
              value={@form_data.vat_id}
              placeholder="GB123456789"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="vat-id"
              phx-hook="TextInput"
              data-field="vat_id"
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Business Reg. Number</label>
            <input
              type="text"
              value={@form_data.business_reg_number}
              placeholder="12345678"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="business-reg-number"
              phx-hook="TextInput"
              data-field="business_reg_number"
            />
          </div>
        </div>

        <p :if={!has_identifier?(@form_data)} class="text-sm text-red-500">
          Please provide at least one identifier
        </p>
      </div>
    </div>

    <%!-- Individual Information Card (KYC) --%>
    <div
      :if={@form_data.entity_type == "individual"}
      class="bg-white border border-gray-200 rounded-xl p-6 mb-6"
    >
      <div class="flex items-center gap-2 mb-6">
        <.icon name="hero-user" class="w-5 h-5 text-gray-700" />
        <h2 class="text-lg font-semibold text-gray-900">
          Legal Representative (KYC - Know Your Customer)
        </h2>
      </div>

      <%!-- Full Name & Date of Birth --%>
      <div class="grid md:grid-cols-2 gap-4 mb-6">
        <div>
          <label class="block text-sm font-medium text-gray-700 mb-2">
            Full Name <span class="text-red-500">*</span>
          </label>
          <input
            type="text"
            value={@form_data.individual_full_name}
            placeholder="Sarah Johnson"
            class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
            id="individual-full-name"
            phx-hook="TextInput"
            data-field="individual_full_name"
          />
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700 mb-2">
            Date of Birth <span class="text-red-500">*</span>
          </label>
          <input
            type="date"
            value={@form_data.individual_dob}
            class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
            id="individual-dob"
            phx-hook="TextInput"
            data-field="individual_dob"
          />
        </div>
      </div>

      <%!-- Home Address --%>
      <div class="border-t border-gray-200 pt-6 mb-6">
        <h3 class="text-base font-semibold text-gray-900 mb-4">Home Address</h3>

        <div class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              Street Address <span class="text-red-500">*</span>
            </label>
            <input
              type="text"
              value={@form_data.individual_street_address}
              placeholder="456 Oak Street"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="individual-street-address"
              phx-hook="TextInput"
              data-field="individual_street_address"
            />
          </div>

          <div class="grid md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                City <span class="text-red-500">*</span>
              </label>
              <input
                type="text"
                value={@form_data.individual_city}
                placeholder="San Francisco"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
                id="individual-city"
                phx-hook="TextInput"
                data-field="individual_city"
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">State/Province</label>
              <input
                type="text"
                value={@form_data.individual_state}
                placeholder="California"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
                id="individual-state"
                phx-hook="TextInput"
                data-field="individual_state"
              />
            </div>
          </div>

          <div class="grid md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                Postal Code <span class="text-red-500">*</span>
              </label>
              <input
                type="text"
                value={@form_data.individual_postal_code}
                placeholder="94103"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
                id="individual-postal-code"
                phx-hook="TextInput"
                data-field="individual_postal_code"
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                Country <span class="text-red-500">*</span>
              </label>
              <div class="relative">
                <select
                  phx-change="select_individual_country"
                  name="individual_country"
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors appearance-none bg-white"
                >
                  <option value="" disabled selected={@form_data.individual_country == nil}>
                    Select country
                  </option>
                  <%= for country <- @countries do %>
                    <option value={country} selected={@form_data.individual_country == country}>
                      {country}
                    </option>
                  <% end %>
                </select>
                <.icon
                  name="hero-chevron-down"
                  class="w-5 h-5 text-gray-400 absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none"
                />
              </div>
            </div>
          </div>
        </div>
      </div>

      <%!-- Government ID --%>
      <div class="border-t border-gray-200 pt-6">
        <h3 class="text-base font-semibold text-gray-900 mb-4">Government ID</h3>

        <div class="grid md:grid-cols-2 gap-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              ID Type <span class="text-red-500">*</span>
            </label>
            <div class="relative">
              <select
                phx-change="select_id_type"
                name="individual_id_type"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors appearance-none bg-white"
              >
                <option value="" disabled selected={@form_data.individual_id_type == nil}>
                  Select ID type
                </option>
                <%= for id_type <- @id_types do %>
                  <option value={id_type} selected={@form_data.individual_id_type == id_type}>
                    {id_type}
                  </option>
                <% end %>
              </select>
              <.icon
                name="hero-chevron-down"
                class="w-5 h-5 text-gray-400 absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none"
              />
            </div>
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">
              ID Number <span class="text-red-500">*</span>
            </label>
            <input
              type="text"
              value={@form_data.individual_id_number}
              placeholder="ID number"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:border-blue-500 focus:ring-2 focus:ring-blue-100 outline-none transition-colors"
              id="individual-id-number"
              phx-hook="TextInput"
              data-field="individual_id_number"
            />
          </div>
        </div>
      </div>
    </div>

    <%!-- Confirmation Checkbox Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <label class="flex items-start gap-3 cursor-pointer">
        <button
          type="button"
          phx-click="toggle_confirm"
          class={[
            "w-5 h-5 rounded border-2 flex items-center justify-center mt-0.5 transition-colors",
            if(@form_data.confirm_accuracy,
              do: "bg-blue-500 border-blue-500",
              else: "border-gray-300 hover:border-gray-400"
            )
          ]}
        >
          <.icon :if={@form_data.confirm_accuracy} name="hero-check" class="w-3.5 h-3.5 text-white" />
        </button>
        <span class="text-sm text-gray-700">
          I confirm the information provided is accurate and I authorize TechCorp to verify this
          information for compliance and payment eligibility. <span class="text-red-500">*</span>
        </span>
      </label>
    </div>
    """
  end

  # Demo Banner Component
  defp demo_banner(assigns) do
    ~H"""
    <div class="bg-white border border-gray-200 rounded-xl p-4 mb-6 flex items-center justify-between">
      <div class="flex items-center gap-2 text-gray-600">
        <.icon name="hero-clock" class="w-5 h-5" />
        <span>Demo mode – Auto-fill sample data</span>
      </div>
      <button
        type="button"
        phx-click="fill_demo_data"
        class="px-4 py-2 border border-gray-300 rounded-lg text-gray-700 font-medium hover:bg-gray-50 transition-colors"
      >
        Fill Demo Data
      </button>
    </div>
    """
  end

  # Step 3: Document Uploads
  defp step_3(assigns) do
    ~H"""
    <%!-- Page Title --%>
    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-gray-900 mb-2">Additional verification</h1>
      <p class="text-gray-500">Only required for some vendors.</p>
    </div>

    <%!-- Demo Mode Banner --%>
    <div class="bg-white border border-gray-200 rounded-xl p-4 mb-6 flex items-center justify-between">
      <div class="flex items-center gap-2 text-gray-600">
        <.icon name="hero-clock" class="w-5 h-5" />
        <span>Demo mode – Simulate document uploads</span>
      </div>
      <button
        type="button"
        phx-click="fill_demo_data"
        class="px-4 py-2 border border-gray-300 rounded-lg text-gray-700 font-medium hover:bg-gray-50 transition-colors"
      >
        Fill Demo Data
      </button>
    </div>

    <%!-- Government ID Upload Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <div class="flex items-center gap-2 mb-2">
        <.icon name="hero-document-text" class="w-5 h-5 text-gray-700" />
        <h2 class="text-lg font-semibold text-gray-900">Government ID Upload</h2>
        <span class="px-2 py-0.5 bg-gray-100 text-gray-600 text-xs font-medium rounded">
          Optional
        </span>
      </div>
      <p class="text-gray-500 text-sm mb-4">
        Upload a copy of your government-issued ID (Passport, Driver's License, or National ID)
      </p>

      <%= if @form_data.government_id_uploaded do %>
        <%!-- Uploaded state --%>
        <div class="border-2 border-emerald-200 bg-emerald-50 rounded-xl p-4">
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3">
              <div class="w-10 h-10 bg-emerald-100 rounded-lg flex items-center justify-center">
                <.icon name="hero-document-check" class="w-5 h-5 text-emerald-600" />
              </div>
              <div>
                <p class="font-medium text-gray-900">{@form_data.government_id_filename}</p>
                <p class="text-sm text-gray-500">Uploaded successfully</p>
              </div>
            </div>
            <button
              type="button"
              phx-click="remove_upload"
              phx-value-type="government_id"
              class="text-gray-400 hover:text-red-500 transition-colors"
            >
              <.icon name="hero-trash" class="w-5 h-5" />
            </button>
          </div>
        </div>
      <% else %>
        <%!-- Upload area --%>
        <button
          type="button"
          phx-click="simulate_upload"
          phx-value-type="government_id"
          class="w-full border-2 border-dashed border-gray-300 rounded-xl p-8 hover:border-gray-400 hover:bg-gray-50 transition-colors cursor-pointer"
        >
          <div class="flex flex-col items-center">
            <.icon name="hero-arrow-up-tray" class="w-8 h-8 text-gray-400 mb-2" />
            <p class="text-gray-600">Click to upload (PDF, JPG, PNG up to 10MB)</p>
          </div>
        </button>
      <% end %>
    </div>

    <%!-- Tax/VAT Certificate Upload Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <div class="flex items-center gap-2 mb-2">
        <.icon name="hero-document-text" class="w-5 h-5 text-gray-700" />
        <h2 class="text-lg font-semibold text-gray-900">Tax/VAT Certificate Upload</h2>
        <span class="px-2 py-0.5 bg-gray-100 text-gray-600 text-xs font-medium rounded">
          Optional
        </span>
      </div>
      <p class="text-gray-500 text-sm mb-4">
        Upload your Tax/VAT registration certificate (W-9, W-8, UTR, VAT Certificate, etc.)
      </p>

      <%= if @form_data.tax_certificate_uploaded do %>
        <%!-- Uploaded state --%>
        <div class="border-2 border-emerald-200 bg-emerald-50 rounded-xl p-4">
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3">
              <div class="w-10 h-10 bg-emerald-100 rounded-lg flex items-center justify-center">
                <.icon name="hero-document-check" class="w-5 h-5 text-emerald-600" />
              </div>
              <div>
                <p class="font-medium text-gray-900">{@form_data.tax_certificate_filename}</p>
                <p class="text-sm text-gray-500">Uploaded successfully</p>
              </div>
            </div>
            <button
              type="button"
              phx-click="remove_upload"
              phx-value-type="tax_certificate"
              class="text-gray-400 hover:text-red-500 transition-colors"
            >
              <.icon name="hero-trash" class="w-5 h-5" />
            </button>
          </div>
        </div>
      <% else %>
        <%!-- Upload area --%>
        <button
          type="button"
          phx-click="simulate_upload"
          phx-value-type="tax_certificate"
          class="w-full border-2 border-dashed border-gray-300 rounded-xl p-8 hover:border-gray-400 hover:bg-gray-50 transition-colors cursor-pointer"
        >
          <div class="flex flex-col items-center">
            <.icon name="hero-arrow-up-tray" class="w-8 h-8 text-gray-400 mb-2" />
            <p class="text-gray-600">Click to upload (PDF, JPG, PNG up to 10MB)</p>
          </div>
        </button>
      <% end %>
    </div>
    """
  end

  # Step 4: Review & Submit
  defp step_4(assigns) do
    ~H"""
    <%!-- Page Title --%>
    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-gray-900 mb-2">Review & Submit</h1>
      <p class="text-gray-500">Please review your information before submitting.</p>
    </div>

    <%!-- Payment Setup Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <div class="flex items-center justify-between mb-4">
        <div class="flex items-center gap-2">
          <.icon name="hero-credit-card" class="w-5 h-5 text-gray-700" />
          <h2 class="text-lg font-semibold text-gray-900">Payment Setup</h2>
        </div>
        <button
          type="button"
          phx-click="go_to_step"
          phx-value-step="1"
          class="flex items-center gap-1 text-gray-500 hover:text-gray-700 transition-colors"
        >
          <.icon name="hero-pencil" class="w-4 h-4" /> Edit
        </button>
      </div>

      <%!-- Currency & Account Holder --%>
      <div class="grid md:grid-cols-2 gap-6 mb-4">
        <div>
          <p class="text-sm text-amber-600 mb-1">Remittance Currency</p>
          <p class="font-medium text-gray-900">
            <%= if @form_data.currency do %>
              <% currency = Enum.find(@currencies, fn c -> c.code == @form_data.currency end) %>
              <span>{currency.flag} {currency.code}</span>
            <% else %>
              <span class="text-gray-400">Not selected</span>
            <% end %>
          </p>
        </div>
        <div>
          <p class="text-sm text-amber-600 mb-1">Account Holder</p>
          <p class="font-medium text-gray-900">
            {if @form_data.account_holder_name != "",
              do: @form_data.account_holder_name,
              else: "Not provided"}
          </p>
          <%= if @form_data.account_holder_type do %>
            <span class="inline-block mt-1 px-2 py-0.5 bg-gray-100 text-gray-600 text-xs font-medium rounded">
              {@form_data.account_holder_type}
            </span>
          <% end %>
        </div>
      </div>

      <%!-- Remittance Emails --%>
      <div class="border-t border-gray-200 pt-4 mb-4">
        <div class="flex items-center gap-2 mb-2">
          <.icon name="hero-envelope" class="w-4 h-4 text-gray-500" />
          <p class="text-sm text-amber-600">Remittance Emails</p>
        </div>
        <div class="flex flex-wrap gap-2">
          <%= for email <- @form_data.emails, email != "" do %>
            <span class="px-3 py-1 bg-gray-100 text-gray-700 text-sm rounded-full border border-gray-200">
              {email}
            </span>
          <% end %>
          <%= if Enum.all?(@form_data.emails, &(&1 == "")) do %>
            <span class="text-gray-400 text-sm">No emails provided</span>
          <% end %>
        </div>
      </div>

      <%!-- Bank Details --%>
      <div class="border-t border-gray-200 pt-4">
        <div class="flex items-center gap-2 mb-2">
          <.icon name="hero-building-library" class="w-4 h-4 text-gray-500" />
          <p class="text-sm text-amber-600">Bank Details (Masked)</p>
        </div>
        <%= if @form_data.routing_number != "" do %>
          <div class="space-y-1 text-gray-700">
            <p>Routing: {@form_data.routing_number}</p>
            <p>Account: ••••{String.slice(@form_data.account_number, -4, 4)}</p>
            <p>Type: {String.downcase(@form_data.account_type || "N/A")}</p>
          </div>
        <% else %>
          <p class="text-gray-400 text-sm">Bank details not provided</p>
        <% end %>
      </div>
    </div>

    <%!-- Business/Individual Information Card --%>
    <%= if @form_data.entity_type == "business" do %>
      <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
        <div class="flex items-center justify-between mb-4">
          <div class="flex items-center gap-2">
            <.icon name="hero-building-office-2" class="w-5 h-5 text-gray-700" />
            <h2 class="text-lg font-semibold text-gray-900">Business Information</h2>
          </div>
          <button
            type="button"
            phx-click="go_to_step"
            phx-value-step="2"
            class="flex items-center gap-1 text-gray-500 hover:text-gray-700 transition-colors"
          >
            <.icon name="hero-pencil" class="w-4 h-4" /> Edit
          </button>
        </div>

        <div class="grid md:grid-cols-2 gap-6 mb-4">
          <div>
            <p class="text-sm text-amber-600 mb-1">Legal Entity Name</p>
            <p class="font-medium text-gray-900">
              {if @form_data.legal_entity_name != "",
                do: @form_data.legal_entity_name,
                else: "Not provided"}
            </p>
          </div>
          <div>
            <p class="text-sm text-amber-600 mb-1">Legal Structure</p>
            <p class="font-medium text-gray-900">
              {format_legal_structure(@form_data.legal_structure)}
            </p>
          </div>
        </div>

        <div class="mb-4">
          <p class="text-sm text-amber-600 mb-1">Business Address</p>
          <p class="font-medium text-gray-900">
            {format_address(@form_data)}
          </p>
        </div>

        <div>
          <p class="text-sm text-amber-600 mb-1">Tax ID</p>
          <p class="font-medium text-gray-900">
            {if @form_data.tax_id != "", do: @form_data.tax_id, else: "Not provided"}
          </p>
        </div>
      </div>
    <% else %>
      <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
        <div class="flex items-center justify-between mb-4">
          <div class="flex items-center gap-2">
            <.icon name="hero-user" class="w-5 h-5 text-gray-700" />
            <h2 class="text-lg font-semibold text-gray-900">Personal Information</h2>
          </div>
          <button
            type="button"
            phx-click="go_to_step"
            phx-value-step="2"
            class="flex items-center gap-1 text-gray-500 hover:text-gray-700 transition-colors"
          >
            <.icon name="hero-pencil" class="w-4 h-4" /> Edit
          </button>
        </div>

        <div class="grid md:grid-cols-2 gap-6 mb-4">
          <div>
            <p class="text-sm text-amber-600 mb-1">Full Name</p>
            <p class="font-medium text-gray-900">
              {if @form_data.individual_full_name != "",
                do: @form_data.individual_full_name,
                else: "Not provided"}
            </p>
          </div>
          <div>
            <p class="text-sm text-amber-600 mb-1">Date of Birth</p>
            <p class="font-medium text-gray-900">
              {if @form_data.individual_dob != "",
                do: @form_data.individual_dob,
                else: "Not provided"}
            </p>
          </div>
        </div>

        <div class="mb-4">
          <p class="text-sm text-amber-600 mb-1">Home Address</p>
          <p class="font-medium text-gray-900">
            {format_individual_address(@form_data)}
          </p>
        </div>

        <div class="grid md:grid-cols-2 gap-6">
          <div>
            <p class="text-sm text-amber-600 mb-1">ID Type</p>
            <p class="font-medium text-gray-900">
              {if @form_data.individual_id_type,
                do: @form_data.individual_id_type,
                else: "Not provided"}
            </p>
          </div>
          <div>
            <p class="text-sm text-amber-600 mb-1">ID Number</p>
            <p class="font-medium text-gray-900">
              {if @form_data.individual_id_number != "",
                do: @form_data.individual_id_number,
                else: "Not provided"}
            </p>
          </div>
        </div>
      </div>
    <% end %>

    <%!-- Documents Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <div class="flex items-center justify-between mb-4">
        <div class="flex items-center gap-2">
          <.icon name="hero-document-text" class="w-5 h-5 text-gray-700" />
          <h2 class="text-lg font-semibold text-gray-900">Documents</h2>
        </div>
        <button
          type="button"
          phx-click="go_to_step"
          phx-value-step="3"
          class="flex items-center gap-1 text-gray-500 hover:text-gray-700 transition-colors"
        >
          <.icon name="hero-pencil" class="w-4 h-4" /> Edit
        </button>
      </div>

      <div class="space-y-3">
        <div class="flex items-center justify-between p-3 bg-gray-50 rounded-lg">
          <div class="flex items-center gap-2">
            <.icon name="hero-document-text" class="w-5 h-5 text-gray-500" />
            <span class="text-gray-700">Government ID</span>
          </div>
          <%= if @form_data.government_id_uploaded do %>
            <span class="flex items-center gap-1 px-2 py-1 bg-emerald-100 text-emerald-700 text-xs font-medium rounded">
              <.icon name="hero-check-circle" class="w-4 h-4" /> Uploaded
            </span>
          <% else %>
            <span class="text-gray-400 text-sm">Not uploaded</span>
          <% end %>
        </div>

        <div class="flex items-center justify-between p-3 bg-gray-50 rounded-lg">
          <div class="flex items-center gap-2">
            <.icon name="hero-document-text" class="w-5 h-5 text-gray-500" />
            <span class="text-gray-700">Tax/VAT Certificate</span>
          </div>
          <%= if @form_data.tax_certificate_uploaded do %>
            <span class="flex items-center gap-1 px-2 py-1 bg-emerald-100 text-emerald-700 text-xs font-medium rounded">
              <.icon name="hero-check-circle" class="w-4 h-4" /> Uploaded
            </span>
          <% else %>
            <span class="text-gray-400 text-sm">Not uploaded</span>
          <% end %>
        </div>
      </div>
    </div>

    <%!-- Confirmation Checkbox Card --%>
    <div class="bg-white border border-gray-200 rounded-xl p-6 mb-6">
      <label class="flex items-start gap-3 cursor-pointer">
        <button
          type="button"
          phx-click="toggle_confirm_payout"
          class={[
            "w-5 h-5 rounded border-2 flex items-center justify-center mt-0.5 transition-colors",
            if(@form_data.confirm_payout,
              do: "bg-blue-500 border-blue-500",
              else: "border-gray-300 hover:border-gray-400"
            )
          ]}
        >
          <.icon :if={@form_data.confirm_payout} name="hero-check" class="w-3.5 h-3.5 text-white" />
        </button>
        <span class="text-sm text-gray-700">
          I confirm the payout details are correct and belong to the account holder listed above.
          <span class="text-red-500">*</span>
        </span>
      </label>
    </div>
    """
  end

  defp format_legal_structure(nil), do: "Not selected"
  defp format_legal_structure(""), do: "Not selected"

  defp format_legal_structure(structure) do
    # Extract abbreviation if available
    cond do
      String.contains?(structure, "LLC") -> "LLC"
      String.contains?(structure, "C-Corp") -> "C-Corp"
      String.contains?(structure, "S Corporation") -> "S-Corp"
      String.contains?(structure, "LP") -> "LP"
      true -> structure
    end
  end

  defp format_address(form_data) do
    parts =
      [
        form_data.street_address,
        form_data.city,
        form_data.state_province,
        form_data.postal_code,
        if(form_data.address_country, do: country_code(form_data.address_country), else: nil)
      ]
      |> Enum.filter(&(&1 && &1 != ""))

    if parts == [] do
      "Not provided"
    else
      Enum.join(parts, ", ")
    end
  end

  defp format_individual_address(form_data) do
    parts =
      [
        form_data.individual_street_address,
        form_data.individual_city,
        form_data.individual_state,
        form_data.individual_postal_code,
        if(form_data.individual_country,
          do: country_code(form_data.individual_country),
          else: nil
        )
      ]
      |> Enum.filter(&(&1 && &1 != ""))

    if parts == [] do
      "Not provided"
    else
      Enum.join(parts, ", ")
    end
  end

  defp country_code("United States"), do: "US"
  defp country_code("United Kingdom"), do: "UK"
  defp country_code("Canada"), do: "CA"
  defp country_code("Germany"), do: "DE"
  defp country_code("France"), do: "FR"
  defp country_code("Australia"), do: "AU"
  defp country_code("Netherlands"), do: "NL"
  defp country_code("Ireland"), do: "IE"
  defp country_code("Singapore"), do: "SG"
  defp country_code("Japan"), do: "JP"
  defp country_code(country), do: country

  # Submission Complete Page
  defp submission_complete(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-50">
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

      <%!-- Blue accent line --%>
      <div class="h-1 bg-gradient-to-r from-blue-500 to-blue-400"></div>

      <%!-- Main Content --%>
      <main class="max-w-2xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <%!-- Success Icon --%>
        <div class="flex justify-center mb-6">
          <div class="w-20 h-20 bg-emerald-100 rounded-full flex items-center justify-center">
            <.icon name="hero-check-circle" class="w-12 h-12 text-emerald-500" />
          </div>
        </div>

        <%!-- Title & Subtitle --%>
        <div class="text-center mb-8">
          <h1 class="text-2xl font-bold text-gray-900 mb-2">Submission Complete!</h1>
          <p class="text-gray-500">
            Thank you! Your information has been securely submitted and is being processed.
          </p>
        </div>

        <%!-- Status Card --%>
        <div class="bg-white border border-gray-200 rounded-xl p-6 mb-8">
          <%!-- Profile Section --%>
          <div class="flex items-center gap-4 pb-5 border-b border-gray-200">
            <div class="w-14 h-14 bg-blue-100 rounded-xl flex items-center justify-center">
              <.icon name="hero-document-text" class="w-7 h-7 text-blue-600" />
            </div>
            <div>
              <p class="font-semibold text-gray-900 text-lg">{get_display_name(@form_data)}</p>
              <div class="flex items-center gap-2 text-gray-500 text-sm">
                <%= if @form_data.currency do %>
                  <% currency = Enum.find(@currencies, fn c -> c.code == @form_data.currency end) %>
                  <span>{currency.flag} {currency.code}</span>
                  <span>•</span>
                <% end %>
                <span>{String.capitalize(@form_data.entity_type)}</span>
              </div>
            </div>
          </div>

          <%!-- Status Items --%>
          <div class="py-4 space-y-3">
            <%!-- Identity Verification --%>
            <div class="flex items-center justify-between p-4 bg-white border border-gray-200 rounded-xl">
              <div class="flex items-center gap-3">
                <.icon name="hero-shield-check" class="w-5 h-5 text-gray-400" />
                <span class="text-gray-700">Identity Verification</span>
              </div>
              <span class="flex items-center gap-1 px-3 py-1 bg-amber-100 text-amber-700 text-xs font-semibold rounded-full">
                <.icon name="hero-clock" class="w-3.5 h-3.5" /> In Review
              </span>
            </div>

            <%!-- Bank Account Verification --%>
            <div class="flex items-center justify-between p-4 bg-white border border-gray-200 rounded-xl">
              <div class="flex items-center gap-3">
                <.icon name="hero-shield-check" class="w-5 h-5 text-gray-400" />
                <span class="text-gray-700">Bank Account Verification</span>
              </div>
              <span class="flex items-center gap-1 px-3 py-1 bg-amber-100 text-amber-700 text-xs font-semibold rounded-full">
                <.icon name="hero-clock" class="w-3.5 h-3.5" /> In Review
              </span>
            </div>

            <%!-- Compliance Check --%>
            <div class="flex items-center justify-between p-4 bg-white border border-gray-200 rounded-xl">
              <div class="flex items-center gap-3">
                <.icon name="hero-shield-check" class="w-5 h-5 text-gray-400" />
                <span class="text-gray-700">Compliance Check</span>
              </div>
              <span class="flex items-center gap-1 px-3 py-1 bg-amber-50 text-amber-600 text-xs font-semibold rounded-full border border-amber-200">
                <.icon name="hero-clock" class="w-3.5 h-3.5" /> Pending
              </span>
            </div>
          </div>

          <%!-- Email Notification Box --%>
          <div class="bg-blue-50 border border-blue-100 rounded-xl p-4 mt-2">
            <div class="flex items-start gap-3">
              <.icon name="hero-envelope" class="w-5 h-5 text-blue-500 mt-0.5" />
              <div>
                <p class="font-medium text-gray-900">We'll keep you updated</p>
                <p class="text-gray-600 text-sm">
                  Status updates will be sent to: {get_primary_email(@form_data)}
                </p>
              </div>
            </div>
          </div>

          <%!-- Security Footer --%>
          <div class="flex items-center justify-center gap-2 pt-5 mt-4 border-t border-gray-200 text-gray-500 text-sm">
            <.icon name="hero-shield-check" class="w-4 h-4" />
            <span>All information is encrypted and securely stored</span>
          </div>
        </div>

        <%!-- Reference Number --%>
        <div class="text-center text-gray-500">
          <p class="text-sm mb-1">Reference Number</p>
          <p class="font-mono font-semibold text-gray-900">{@reference_number}</p>
        </div>
      </main>
    </div>
    """
  end

  defp get_display_name(form_data) do
    if form_data.entity_type == "individual" do
      if form_data.individual_full_name != "",
        do: form_data.individual_full_name,
        else: "Individual"
    else
      if form_data.legal_entity_name != "", do: form_data.legal_entity_name, else: "Business"
    end
  end

  defp get_primary_email(form_data) do
    case Enum.find(form_data.emails, &(&1 != "")) do
      nil -> "No email provided"
      email -> email
    end
  end

  # Placeholder for future steps
  defp step_placeholder(assigns) do
    ~H"""
    <div class="text-center mb-8">
      <h1 class="text-2xl font-bold text-gray-900 mb-2">Step {@current_step}</h1>
      <p class="text-gray-500">This step is under construction.</p>
    </div>

    <div class="bg-white border border-gray-200 rounded-xl p-8 text-center">
      <.icon name="hero-wrench-screwdriver" class="w-12 h-12 text-gray-400 mx-auto mb-4" />
      <p class="text-gray-600">Additional verification steps will be added here.</p>
    </div>
    """
  end
end
