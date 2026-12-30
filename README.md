# Golf

A web app for running golf tournaments with live scoring.

Players or scorers enter scores hole by hole from their phones on the course,
and everyone following the event sees the leaderboard update as the scores
arrive. The app also keeps the records a club or regular group needs across a
season: players, results and money won.

This is a personal project, built to learn Elixir and Phoenix. It is in early
development and the features below are planned, not finished.

## Planned features

- **Live score entry:** hole-by-hole entry from a phone browser, with no app
  to install.
- **Live leaderboard:** updates for every viewer as each score is entered.
- **Skins:** gross or net, with or without carryover, shown live during the
  round.
- **Other formats:** Stableford, match play and best ball, added later.
- **Players:** a record for each player, including handicap index.
- **Courses:** par, yardage and stroke index for every hole, used for net
  scoring.
- **Tournament results:** a permanent record of each event once it is
  finalised.
- **Money list:** payouts per tournament and total winnings per player for the
  season.

## How it works

- A tournament belongs to a season and is played on a course.
- Each player's entry stores the handicap they played off that day, so later
  handicap changes do not alter old results.
- Scores are stored one row per player per hole.
- Skins and other results are calculated from the scores, so they can be
  recomputed live as scores come in.
- Finalising a tournament locks its scores and records the payouts. Payouts
  are stored, not recalculated, so the money list reflects what was paid.
- Money is stored as whole cents.

## Technology

- Elixir and Phoenix, with LiveView for the live pages
- Phoenix PubSub to push score updates to viewers
- PostgreSQL through Ecto
- ExUnit for tests
- Docker Compose for the development environment

## Development

The development environment runs in Docker and connects to an existing
PostgreSQL server.

1. Copy `.env.example` to `.env` and set `DATABASE_URL` and
   `TEST_DATABASE_URL`.
2. Start the container and set up the app:

        docker compose up -d
        docker compose exec app mix deps.get
        docker compose exec app mix ecto.create
        docker compose exec app mix ecto.migrate

3. Run the app, then open http://localhost:4000:

        docker compose exec app mix phx.server

4. Run the tests:

        docker compose exec app mix test

## Working with AI assistants

`AGENTS.md` holds the instructions for AI coding tools used on this project.
Because this is a learning project, it asks them to act as a tutor and
reviewer and not to write the application code.