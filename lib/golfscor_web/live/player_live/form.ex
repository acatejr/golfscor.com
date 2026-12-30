defmodule GolfscorWeb.PlayerLive.Form do
  use GolfscorWeb, :live_view

  alias Golfscor.Golfscor.Players
  alias Golfscor.Golfscor.Players.Player

  @impl true
  def handle_params(params, _uri, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    player = %Player{}

    socket
    |> assign(:page_title, "New Player")
    |> assign(:player, player)
    |> assign(:form, to_form(Players.change_player(player)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    player = Players.get_player!(id)

    socket
    |> assign(:page_title, "Edit Player")
    |> assign(:player, player)
    |> assign(:form, to_form(Players.change_player(player)))
  end

  @impl true
  def handle_event("validate", %{"player" => player_params}, socket) do
    changeset = Players.change_player(socket.assigns.player, player_params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"player" => player_params}, socket) do
    save_player(socket, socket.assigns.live_action, player_params)
  end

  defp save_player(socket, :new, player_params) do
    case Players.create_player(player_params) do
      {:ok, player} ->
        {:noreply,
         socket
         |> put_flash(:info, "Player created successfully")
         |> push_navigate(to: ~p"/players/#{player}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_player(socket, :edit, player_params) do
    case Players.update_player(socket.assigns.player, player_params) do
      {:ok, player} ->
        {:noreply,
         socket
         |> put_flash(:info, "Player updated successfully")
         |> push_navigate(to: ~p"/players/#{player}")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="max-w-xl mx-auto p-6">
        <h1 class="text-2xl font-bold mb-6">{@page_title}</h1>

        <.form for={@form} id="player-form" phx-change="validate" phx-submit="save" class="space-y-4">
          <.input field={@form[:first_name]} type="text" label="First name" />
          <.input field={@form[:last_name]} type="text" label="Last name" />
          <.input field={@form[:email]} type="email" label="Email" />
          <.input field={@form[:phone]} type="tel" label="Phone" />
          <.input field={@form[:handicap_index]} type="number" label="Handicap index" step="0.1" />

          <div class="flex items-center gap-4 pt-2">
            <button type="submit" class="btn btn-primary">Save</button>
            <.link navigate={~p"/players"} class="btn btn-ghost">Cancel</.link>
          </div>
        </.form>
      </div>
    </Layouts.app>
    """
  end
end
