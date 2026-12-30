defmodule GolfscorWeb.PlayerLive.IndexTest do
  use GolfscorWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Golfscor.Golfscor.PlayersFixtures

  test "lists all players", %{conn: conn} do
    player1 = player_fixture(first_name: "Tiger", last_name: "Woods")
    player2 = player_fixture(first_name: "Jack", last_name: "Nicklaus")

    {:ok, view, _html} = live(conn, ~p"/players")

    assert has_element?(view, "#players-#{player1.id}", "Tiger Woods")
    assert has_element?(view, "#players-#{player2.id}", "Jack Nicklaus")
  end

  test "renders player details", %{conn: conn} do
    player =
      player_fixture(
        first_name: "Rory",
        last_name: "McIlroy",
        email: "rory@example.com",
        handicap_index: 2.8
      )

    {:ok, view, _html} = live(conn, ~p"/players")

    assert has_element?(view, "#players-#{player.id}", "rory@example.com")
    assert has_element?(view, "#players-#{player.id}", "HCP: 2.8")
  end

  test "deletes a player", %{conn: conn} do
    player = player_fixture()
    {:ok, view, _html} = live(conn, ~p"/players")

    assert has_element?(view, "#players-#{player.id}")

    view
    |> element("#players-#{player.id} button", "Delete")
    |> render_click()

    refute has_element?(view, "#players-#{player.id}")
  end

  test "shows an empty state when there are no players", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/players")

    assert has_element?(view, "#players-empty", "No players yet.")
  end
end
