defmodule Golfscor.Golfscor.Players do
  alias Golfscor.Repo
  alias Golfscor.Golfscor.Players.Player

  def list_players do
    Repo.all(Player)
  end

  def get_player!(id), do: Repo.get!(Player, id)

  def create_player(attrs \\ %{}) do
    result =
      %Player{}
      |> Player.changeset(attrs)
      |> Repo.insert()

    with {:ok, player} <- result do
      broadcast({:player_created, player})
    end

    result
  end

  def update_player(%Player{} = player, attrs) do
    result =
      player
      |> Player.changeset(attrs)
      |> Repo.update()

    with {:ok, player} <- result do
      broadcast({:player_updated, player})
    end

    result
  end

  def delete_player(%Player{} = player) do
    result = Repo.delete(player)

    with {:ok, player} <- result do
      broadcast({:player_deleted, player})
    end

    result
  end

  defp broadcast(message) do
    if Application.get_env(:golfscor, :broadcast_changes, true) do
      Phoenix.PubSub.broadcast(Golfscor.PubSub, "players", message)
    end

    :ok
  end

  def change_player(%Player{} = player, attrs \\ %{}) do
    Player.changeset(player, attrs)
  end
end
