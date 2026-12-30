alias Golfscor.Repo
alias Golfscor.Golfscor.Players.Player

# Reset the players table so seeds can be re-run cleanly.
Repo.delete_all(Player)

players = [
  %{
    first_name: "Tiger",
    last_name: "Woods",
    email: "tiger.woods@example.com",
    phone: "555-0101",
    handicap_index: 4.2
  },
  %{
    first_name: "Jack",
    last_name: "Nicklaus",
    email: "jack.nicklaus@example.com",
    phone: "555-0102",
    handicap_index: 3.8
  },
  %{
    first_name: "Arnold",
    last_name: "Palmer",
    email: "arnold.palmer@example.com",
    phone: "555-0103",
    handicap_index: 5.5
  },
  %{
    first_name: "Sam",
    last_name: "Snead",
    email: "sam.snead@example.com",
    phone: "555-0104",
    handicap_index: 4.0
  },
  %{
    first_name: "Gary",
    last_name: "Player",
    email: "gary.player@example.com",
    phone: "555-0105",
    handicap_index: 5.0
  },
  %{
    first_name: "Tom",
    last_name: "Watson",
    email: "tom.watson@example.com",
    phone: "555-0106",
    handicap_index: 5.7
  },
  %{
    first_name: "Phil",
    last_name: "Mickelson",
    email: "phil.mickelson@example.com",
    phone: "555-0107",
    handicap_index: 3.5
  },
  %{
    first_name: "Rory",
    last_name: "McIlroy",
    email: "rory.mcilroy@example.com",
    phone: "555-0108",
    handicap_index: 2.8
  },
  %{
    first_name: "Scottie",
    last_name: "Scheffler",
    email: "scottie.scheffler@example.com",
    phone: "555-0109",
    handicap_index: 2.6
  },
  %{
    first_name: "Jon",
    last_name: "Rahm",
    email: "jon.rahm@example.com",
    phone: "555-0110",
    handicap_index: 3.1
  },
  %{
    first_name: "Jordan",
    last_name: "Spieth",
    email: "jordan.spieth@example.com",
    phone: "555-0111",
    handicap_index: 4.5
  },
  %{
    first_name: "Vijay",
    last_name: "Singh",
    email: "vijay.singh@example.com",
    phone: "555-0112",
    handicap_index: 5.2
  }
]

Enum.each(players, fn attrs ->
  %Player{}
  |> Player.changeset(attrs)
  |> Repo.insert!()
end)

IO.puts("Seeded #{length(players)} players.")
