defmodule GolfscorWeb.PlayerLive.ShowTest do
  use GolfscorWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Golfscor.Golfscor.PlayersFixtures

  test "shows player details", %{conn: conn} do
    player = player_fixture(first_name: "Show", last_name: "Page")

    {:ok, view, _html} = live(conn, ~p"/players/#{player}")

    assert has_element?(view, "h1", "Show Page")
    assert has_element?(view, "p", "Email: #{player.email}")
    assert has_element?(view, "p", "Phone: #{player.phone}")
    assert has_element?(view, "p", "Handicap Index: #{player.handicap_index}")
    assert has_element?(view, "[href=\"#{~p"/players/#{player}/edit"}\"]")
  end
end
