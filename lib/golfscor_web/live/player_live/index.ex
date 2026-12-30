defmodule GolfscorWeb.PlayerLive.Index do
  use GolfscorWeb, :live_view

  alias Golfscor.Golfscor.Players

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(Golfscor.PubSub, "players")
    end

    {:ok, stream(socket, :players, Players.list_players())}
  end

  @impl true
  def handle_info({:player_created, player}, socket) do
    {:noreply, stream_insert(socket, :players, player)}
  end

  def handle_info({:player_updated, player}, socket) do
    {:noreply, stream_insert(socket, :players, player)}
  end

  def handle_info({:player_deleted, player}, socket) do
    {:noreply, stream_delete(socket, :players, player)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    player = Players.get_player!(id)
    {:ok, _} = Players.delete_player(player)

    {:noreply,
     socket
     |> stream_delete(:players, player)
     |> put_flash(:info, "Player deleted successfully")}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="max-w-4xl mx-auto p-6">
        <div class="flex justify-between items-center mb-6">
          <h1 class="text-2xl font-bold">Players</h1>
          <.link navigate={~p"/players/new"} class="btn btn-primary">
            New Player
          </.link>
        </div>

        <div id="players" phx-update="stream" class="divide-y">
          <div id="players-empty" class="hidden only:block text-gray-500 py-4">No players yet.</div>

          <div
            :for={{id, player} <- @streams.players}
            id={id}
            class="py-4 flex flex-col sm:flex-row sm:justify-between sm:items-center gap-2"
          >
            <div>
              <.link navigate={~p"/players/#{player}"} class="font-medium hover:underline">
                {player.first_name} {player.last_name}
              </.link>
              <div class="text-sm text-gray-500">{player.email}</div>
            </div>
            <div class="flex items-center gap-3 text-sm">
              <span class="badge badge-ghost">HCP: {player.handicap_index}</span>
              <.link patch={~p"/players/#{player}/edit"} class="btn btn-ghost btn-sm">
                Edit
              </.link>
              <button
                phx-click="delete"
                phx-value-id={player.id}
                data-confirm="Are you sure?"
                class="btn btn-error btn-sm"
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
