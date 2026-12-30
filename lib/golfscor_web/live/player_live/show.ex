defmodule GolfscorWeb.PlayerLive.Show do
  use GolfscorWeb, :live_view

  alias Golfscor.Golfscor.Players

  @impl true
  def handle_params(%{"id" => id}, _uri, socket) do
    {:noreply,
     socket
     |> assign(:page_title, "Player Details")
     |> assign(:player, Players.get_player!(id))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="max-w-4xl mx-auto p-6">
        <div class="flex justify-between items-center mb-6">
          <h1 class="text-2xl font-bold">
            {@player.first_name} {@player.last_name}
          </h1>
          <div class="flex gap-2">
            <.link patch={~p"/players/#{@player}/edit"} class="btn btn-ghost btn-sm">
              Edit
            </.link>
            <.link navigate={~p"/players"} class="btn btn-ghost btn-sm">
              Back
            </.link>
          </div>
        </div>

        <div class="card bg-base-100 shadow-sm border border-base-300">
          <div class="card-body space-y-2">
            <p><span class="font-medium">Email:</span> {@player.email}</p>
            <p><span class="font-medium">Phone:</span> {@player.phone}</p>
            <p><span class="font-medium">Handicap Index:</span> {@player.handicap_index}</p>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
