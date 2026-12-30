defmodule Golfscor.Golfscor.Players.PlayerTest do
  use Golfscor.DataCase, async: true

  alias Golfscor.Golfscor.Players.Player
  import Golfscor.Golfscor.PlayersFixtures

  test "changeset with valid attributes is valid" do
    assert %Ecto.Changeset{valid?: true} = Player.changeset(%Player{}, valid_player_attributes())
  end

  test "changeset validates required fields" do
    required = [:first_name, :last_name, :email, :phone, :handicap_index]

    for field <- required do
      attrs =
        valid_player_attributes()
        |> Map.put(field, nil)

      changeset = Player.changeset(%Player{}, attrs)

      assert %{^field => ["can't be blank"]} = errors_on(changeset)
    end
  end
end
