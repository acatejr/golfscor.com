defmodule Golfscor.Golfscor.Players.Player do
  use Ecto.Schema
  import Ecto.Changeset

  schema "players" do
    field :first_name, :string
    field :last_name, :string
    field :email, :string
    field :phone, :string
    field :handicap_index, :float

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(player, attrs) do
    player
    |> cast(attrs, [:first_name, :last_name, :email, :phone, :handicap_index])
    |> validate_required([:first_name, :last_name, :email, :phone, :handicap_index])
  end
end
