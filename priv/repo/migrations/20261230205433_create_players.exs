defmodule Golfscor.Repo.Migrations.CreatePlayers do
  use Ecto.Migration

  def change do
    create table(:players) do
      add :first_name, :string
      add :last_name, :string
      add :email, :string
      add :phone, :string
      add :handicap_index, :float

      timestamps(type: :utc_datetime)
    end
  end
end
