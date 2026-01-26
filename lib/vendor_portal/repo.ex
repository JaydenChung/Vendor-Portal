defmodule VendorPortal.Repo do
  use Ecto.Repo,
    otp_app: :vendor_portal,
    adapter: Ecto.Adapters.Postgres
end
