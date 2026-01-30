defmodule VendorPortal.Domain do
  @moduledoc """
  The Ash domain for Vendor Portal.

  This domain contains resources for vendor management such as:
  - Vendors
  - Contracts
  - Documents
  - Communications

  Register Ash resources here as you create them.
  """

  use Ash.Domain

  resources do
    # Add your Ash resources here as you create them
    # Example:
    # resource VendorPortal.Resources.Vendor
    # resource VendorPortal.Resources.Contract
  end
end

