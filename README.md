# Megategories

Online "Państwa miasta": 5 rounds, a random letter each round, 4 categories (countries, cities, animals, vegetables/plants/fruit). Answers are checked against Wikipedia. Play a random online opponent or a bot (easy, medium, hard).

## Setup

1. Create a project at [supabase.com](https://supabase.com).
2. **Authentication > Providers**: enable **Anonymous sign-ins**.
3. **SQL editor**: paste and run `schema.sql`.
4. **Settings > API**: copy the project URL and the `anon` key into the top of the script in `index.html` (`SB_URL`, `SB_KEY`). The anon key is safe to publish.
5. Push the folder to GitHub, then **Settings > Pages** and deploy from the main branch.

## Scoring

| Situation | Points |
|---|---|
| Only you have a valid answer | 15 |
| Both valid, different answers | 10 each |
| Both valid, same answer | 5 each |

When one player fills all four categories, a 10 second countdown starts for the round. A round also ends after 90 seconds.

## Storage

Gameplay runs over Supabase Realtime Broadcast, so rounds and answers are never written to the database and disappear when the round ends. The database only holds `profiles` (username and wins) and the short-lived matchmaking `queue`.

## Notes

- Wins are written by the client, so a determined player could edit their own count. For a hobby game that is fine; for a competitive one, move scoring into a Supabase Edge Function.
- Category checking uses Wikipedia descriptions and categories, so a few valid answers may be rejected and a few odd ones accepted.
