defmodule Golfscor.Golfscor.PlayersFixtures do
  alias Golfscor.Golfscor.Players.Player
  alias Golfscor.Repo

  @doc """
  Generates valid default player attributes.
  """
  def valid_player_attributes(attrs \\ %{}) do
    Enum.into(attrs, %{
      first_name: "Jane",
      last_name: "Doe",
      email: "jane.doe#{System.unique_integer([:positive])}@example.com",
      phone: "555-#{Enum.random(1000..9999)}",
      handicap_index: 5.0
    })
  end

  @doc """
  Creates a player using valid default attributes, merged with `attrs`.
  """
  def player_fixture(attrs \\ %{}) do
    {:ok, player} =
      %Player{}
      |> Player.changeset(valid_player_attributes(attrs))
      |> Repo.insert()

    player
  end
end
