defmodule Golfscor.Golfscor.PlayersTest do
  use Golfscor.DataCase, async: true

  alias Golfscor.Golfscor.Players
  alias Golfscor.Golfscor.Players.Player
  import Golfscor.Golfscor.PlayersFixtures

  test "list_players/0 returns all players" do
    player1 = player_fixture()
    player2 = player_fixture(first_name: "John", last_name: "Smith")

    assert Players.list_players() |> Enum.map(& &1.id) == [player1.id, player2.id]
  end

  test "get_player!/1 returns the player with given id" do
    player = player_fixture()
    assert Players.get_player!(player.id) == player
  end

  test "create_player/1 with valid data creates a player" do
    valid_attrs = valid_player_attributes()
    assert {:ok, %Player{} = player} = Players.create_player(valid_attrs)
    assert player.first_name == valid_attrs.first_name
    assert player.last_name == valid_attrs.last_name
    assert player.email == valid_attrs.email
    assert player.phone == valid_attrs.phone
    assert player.handicap_index == valid_attrs.handicap_index
  end

  test "create_player/1 with invalid data returns an error changeset" do
    assert {:error, %Ecto.Changeset{}} = Players.create_player(%{})
  end

  test "update_player/2 with valid data updates the player" do
    player = player_fixture()
    update_attrs = %{first_name: "Updated", handicap_index: 1.0}
    assert {:ok, %Player{} = updated} = Players.update_player(player, update_attrs)
    assert updated.first_name == "Updated"
    assert updated.handicap_index == 1.0
  end

  test "update_player/2 with invalid data returns an error changeset" do
    player = player_fixture()
    assert {:error, %Ecto.Changeset{}} = Players.update_player(player, %{first_name: nil})
    assert player == Players.get_player!(player.id)
  end

  test "delete_player/1 deletes the player" do
    player = player_fixture()
    assert {:ok, %Player{}} = Players.delete_player(player)
    assert_raise Ecto.NoResultsError, fn -> Players.get_player!(player.id) end
  end

  test "change_player/2 returns a player changeset" do
    player = player_fixture()
    assert %Ecto.Changeset{} = Players.change_player(player)
  end
end
