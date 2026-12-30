defmodule GolfscorWeb.PageController do
  use GolfscorWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
