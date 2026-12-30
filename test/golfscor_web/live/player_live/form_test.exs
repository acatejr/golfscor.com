defmodule GolfscorWeb.PlayerLive.FormTest do
  use GolfscorWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Golfscor.Golfscor.PlayersFixtures

  test "creates a new player", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/players/new")
    assert has_element?(view, "#player-form")

    attrs = valid_player_attributes(first_name: "New", last_name: "Player")

    assert {:error, {:live_redirect, %{to: path}}} =
             view
             |> form("#player-form", player: attrs)
             |> render_submit()

    assert path =~ ~p"/players/"
    {:ok, view, _html} = live(conn, path)

    assert has_element?(view, "h1", "#{attrs.first_name} #{attrs.last_name}")
    assert has_element?(view, "p", "Email: #{attrs.email}")
  end

  test "shows validation errors when creating a player", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/players/new")

    view
    |> form("#player-form", player: %{first_name: nil})
    |> render_change()

    assert has_element?(view, "#player-form", "can't be blank")
  end

  test "updates an existing player", %{conn: conn} do
    player = player_fixture()
    {:ok, view, _html} = live(conn, ~p"/players/#{player}/edit")
    assert has_element?(view, "#player-form")

    assert {:error, {:live_redirect, %{to: path}}} =
             view
             |> form("#player-form", player: %{first_name: "Updated"})
             |> render_submit()

    assert path == ~p"/players/#{player}"
    {:ok, view, _html} = live(conn, path)

    assert has_element?(view, "h1", "Updated #{player.last_name}")
    refute has_element?(view, "h1", player.first_name)
  end

  test "shows validation errors when updating a player", %{conn: conn} do
    player = player_fixture()
    {:ok, view, _html} = live(conn, ~p"/players/#{player}/edit")

    view
    |> form("#player-form", player: %{email: nil})
    |> render_change()

    assert has_element?(view, "#player-form", "can't be blank")
  end
end
