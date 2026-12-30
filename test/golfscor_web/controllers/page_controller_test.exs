defmodule GolfscorWeb.PageControllerTest do
  use GolfscorWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Peace of mind from prototype to production"
  end

  test "home page links to the players page", %{conn: conn} do
    conn = get(conn, ~p"/")
    html = html_response(conn, 200)

    assert html =~ ~s(href="/players")
    assert html =~ "Players"
  end
end
