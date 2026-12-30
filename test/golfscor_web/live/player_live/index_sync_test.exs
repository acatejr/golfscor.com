defmodule GolfscorWeb.PlayerLive.IndexSyncTest do
  use GolfscorWeb.ConnCase

  import Phoenix.LiveViewTest
  import Golfscor.Golfscor.PlayersFixtures

  test "index updates in real time when another client creates a player", %{conn: conn} do
    # Real-time broadcasts are normally disabled in tests to avoid cross-test noise.
    # Turn them on temporarily for this single synchronous test.
    original = Application.get_env(:golfscor, :broadcast_changes)
    Application.put_env(:golfscor, :broadcast_changes, true)
    on_exit(fn -> Application.put_env(:golfscor, :broadcast_changes, original) end)

    Phoenix.PubSub.subscribe(Golfscor.PubSub, "players")
    {:ok, view, _html} = live(conn, ~p"/players")

    player = player_fixture(first_name: "Synced", last_name: "Player")

    assert_receive {:player_created, ^player}, 500

    # Render flushes the LiveView mailbox and applies the PubSub update.
    render(view)

    assert has_element?(view, "#players-#{player.id}", "Synced Player")
  end
end
