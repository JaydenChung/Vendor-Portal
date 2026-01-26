defmodule VendorPortalWeb.PageController do
  use VendorPortalWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
