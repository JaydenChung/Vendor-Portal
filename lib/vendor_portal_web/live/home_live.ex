defmodule VendorPortalWeb.HomeLive do
  @moduledoc """
  The landing page for the Vendor Portal multi-entity platform.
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
        <%!-- Header/Navigation --%>
        <header class="fixed top-0 left-0 right-0 z-50 bg-white border-b border-gray-100">
          <nav class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex items-center justify-between h-16">
              <%!-- Logo --%>
              <div class="flex items-center gap-2">
                <div class="w-9 h-9 bg-blue-500 rounded-lg flex items-center justify-center">
                  <.icon name="hero-document-text" class="w-5 h-5 text-white" />
                </div>
                <span class="text-lg font-semibold text-gray-900">SecurePay Corp</span>
              </div>

              <%!-- Nav Links --%>
              <div class="hidden md:flex items-center gap-8">
                <a
                  href="#features"
                  class="text-gray-600 hover:text-gray-900 font-medium transition-colors"
                >
                  Features
                </a>
                <a
                  href="#security"
                  class="text-gray-600 hover:text-gray-900 font-medium transition-colors"
                >
                  Security
                </a>
                <.link
                  navigate={~p"/vendor"}
                  class="px-4 py-2 border border-gray-300 rounded-lg text-gray-700 font-medium hover:bg-gray-50 transition-colors"
                >
                  Vendor Portal
                </.link>
              </div>

              <%!-- Mobile menu button --%>
              <button class="md:hidden p-2 text-gray-600 hover:text-gray-900" id="mobile-menu-btn">
                <.icon name="hero-bars-3" class="w-6 h-6" />
              </button>
            </div>
          </nav>
        </header>

        <%!-- Hero Section --%>
        <section class="relative pt-32 pb-20 px-4 sm:px-6 lg:px-8 overflow-hidden">
          <%!-- Decorative background dots --%>
          <div class="absolute inset-0 overflow-hidden pointer-events-none">
            <div class="absolute top-20 right-10 w-64 h-64 opacity-20">
              <svg viewBox="0 0 200 200" class="w-full h-full text-gray-300">
                <pattern id="dots-1" x="0" y="0" width="20" height="20" patternUnits="userSpaceOnUse">
                  <circle cx="2" cy="2" r="1.5" fill="currentColor" />
                </pattern>
                <rect x="0" y="0" width="200" height="200" fill="url(#dots-1)" />
              </svg>
            </div>
            <div class="absolute bottom-10 left-10 w-48 h-48 opacity-20">
              <svg viewBox="0 0 200 200" class="w-full h-full text-gray-300">
                <pattern id="dots-2" x="0" y="0" width="20" height="20" patternUnits="userSpaceOnUse">
                  <circle cx="2" cy="2" r="1.5" fill="currentColor" />
                </pattern>
                <rect x="0" y="0" width="200" height="200" fill="url(#dots-2)" />
              </svg>
            </div>
          </div>

          <div class="max-w-4xl mx-auto text-center relative">
            <h1 class="text-4xl sm:text-5xl lg:text-6xl font-bold text-gray-900 leading-tight">
              <span class="italic">Streamlined Vendor</span>
              <br />
              <span class="text-blue-500">Onboarding & Management</span>
            </h1>

            <p class="mt-6 text-lg text-gray-600 max-w-2xl mx-auto">
              Secure, compliant, and efficient vendor onboarding with automated KYB/KYC
              verification, banking validation, and seamless payment processing.
            </p>

            <div class="mt-10 flex flex-col sm:flex-row gap-4 justify-center">
              <.link
                navigate={~p"/onboarding"}
                class={[
                  "inline-flex items-center justify-center gap-2 px-6 py-3",
                  "bg-blue-500 text-white font-semibold rounded-lg",
                  "hover:bg-blue-600 transition-colors shadow-lg shadow-blue-500/25"
                ]}
              >
                Start Vendor Onboarding <.icon name="hero-arrow-right" class="w-5 h-5" />
              </.link>
              <button class={[
                "inline-flex items-center justify-center px-6 py-3",
                "border border-gray-300 text-gray-700 font-semibold rounded-lg",
                "hover:bg-gray-50 transition-colors"
              ]}>
                View Demo
              </button>
            </div>
          </div>
        </section>

        <%!-- Features Section --%>
        <section id="features" class="py-20 px-4 sm:px-6 lg:px-8 bg-gray-50/50">
          <div class="max-w-7xl mx-auto">
            <div class="text-center mb-16">
              <h2 class="text-3xl font-bold text-gray-900">
                Complete Vendor Management Solution
              </h2>
              <p class="mt-4 text-lg text-gray-600 max-w-2xl mx-auto">
                Everything you need to onboard, verify, and manage vendor relationships efficiently
                and securely.
              </p>
            </div>

            <div class="grid md:grid-cols-3 gap-8">
              <%!-- KYB/KYC Compliance Card --%>
              <div class="bg-white rounded-xl border border-gray-200 p-8 hover:shadow-lg transition-shadow">
                <div class="w-14 h-14 bg-blue-50 rounded-xl flex items-center justify-center mb-6">
                  <.icon name="hero-document-check" class="w-7 h-7 text-blue-500" />
                </div>
                <h3 class="text-xl font-semibold text-gray-900 mb-3">KYB/KYC Compliance</h3>
                <p class="text-gray-600">
                  Automated business verification with comprehensive Know Your Business and Know
                  Your Customer checks.
                </p>
              </div>

              <%!-- Bank Verification Card --%>
              <div class="bg-white rounded-xl border border-gray-200 p-8 hover:shadow-lg transition-shadow">
                <div class="w-14 h-14 bg-emerald-50 rounded-xl flex items-center justify-center mb-6">
                  <.icon name="hero-shield-check" class="w-7 h-7 text-emerald-500" />
                </div>
                <h3 class="text-xl font-semibold text-gray-900 mb-3">Bank Verification</h3>
                <p class="text-gray-600">
                  Secure banking information validation with real-time account verification and OFAC screening.
                </p>
              </div>

              <%!-- Vendor Dashboard Card --%>
              <div class="bg-white rounded-xl border border-gray-200 p-8 hover:shadow-lg transition-shadow">
                <div class="w-14 h-14 bg-amber-50 rounded-xl flex items-center justify-center mb-6">
                  <.icon name="hero-user-group" class="w-7 h-7 text-amber-600" />
                </div>
                <h3 class="text-xl font-semibold text-gray-900 mb-3">Vendor Dashboard</h3>
                <p class="text-gray-600">
                  Self-service portal for vendors to manage their information and request changes seamlessly.
                </p>
              </div>
            </div>
          </div>
        </section>

        <%!-- Security Section --%>
        <section id="security" class="py-20 px-4 sm:px-6 lg:px-8">
          <div class="max-w-7xl mx-auto">
            <div class="text-center mb-16">
              <h2 class="text-3xl font-bold text-gray-900">
                Enterprise-Grade Security
              </h2>
              <p class="mt-4 text-lg text-gray-600 max-w-2xl mx-auto">
                Your data is protected with bank-level encryption and compliance standards.
              </p>
            </div>

            <div class="grid grid-cols-2 md:grid-cols-4 gap-8">
              <div class="text-center">
                <div class="text-3xl font-bold text-blue-500 mb-2">256-bit</div>
                <div class="text-gray-600">SSL Encryption</div>
              </div>
              <div class="text-center">
                <div class="text-3xl font-bold text-blue-500 mb-2">SOC 2</div>
                <div class="text-gray-600">Compliant</div>
              </div>
              <div class="text-center">
                <div class="text-3xl font-bold text-blue-500 mb-2">GDPR</div>
                <div class="text-gray-600">Ready</div>
              </div>
              <div class="text-center">
                <div class="text-3xl font-bold text-blue-500 mb-2">24/7</div>
                <div class="text-gray-600">Monitoring</div>
              </div>
            </div>
          </div>
        </section>

        <%!-- CTA Section --%>
        <section class="py-20 px-4 sm:px-6 lg:px-8 bg-gray-50/50">
          <div class="max-w-4xl mx-auto text-center">
            <h2 class="text-3xl font-bold text-gray-900">
              Ready to get started?
            </h2>
            <p class="mt-4 text-lg text-gray-600">
              Join thousands of businesses using our vendor management platform.
            </p>
            <div class="mt-8">
              <.link
                navigate={~p"/onboarding"}
                class={[
                  "inline-flex items-center justify-center gap-2 px-6 py-3",
                  "bg-blue-500 text-white font-semibold rounded-lg",
                  "hover:bg-blue-600 transition-colors shadow-lg shadow-blue-500/25"
                ]}
              >
                Start Onboarding Process <.icon name="hero-arrow-right" class="w-5 h-5" />
              </.link>
            </div>
          </div>
        </section>

        <%!-- Footer --%>
        <footer class="border-t border-gray-200 py-8 px-4 sm:px-6 lg:px-8">
          <div class="max-w-7xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4">
            <div class="flex items-center gap-2">
              <div class="w-8 h-8 bg-blue-500 rounded-lg flex items-center justify-center">
                <.icon name="hero-document-text" class="w-4 h-4 text-white" />
              </div>
              <span class="font-semibold text-gray-900">SecurePay Corp</span>
            </div>
            <p class="text-gray-500 text-sm">
              © 2024 SecurePay Corp. All rights reserved.
            </p>
          </div>
        </footer>
      </div>
    </Layouts.marketing>
    """
  end
end
