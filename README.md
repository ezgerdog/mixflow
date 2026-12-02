# 🎨 Mix Flow

**Paint the flow. Mix to match. Beat the clock.** A color-mixing conveyor puzzle against the clock, with a weekly global leaderboard. Built from scratch with vanilla JavaScript and Canvas, one file, no build step. The only dependency is supabase-js, which handles live matchmaking.

▶️ **Play:** https://ezgerdog.github.io/mixflow/

## How it plays
White blocks flow along conveyor belts into colored boxes. You drag paint gates onto the belts, and every block that passes through a gate picks up its paint:

- 🔴 + 🟡 = 🟠  ·  🟡 + 🔵 = 🟢  ·  🔴 + 🔵 = 🟣
- 🔴 + 🟡 + 🔵 = 🟤 mud (paint can't be washed off)

Every level has a countdown. Solve the board in time and the next, harder level starts right away. You have **3 ❤️ lives**: running out of time costs a life and restarts the level, and every 5 levels cleared gives a life back. Three par solves in a row also give a life back (or a spare heart, if your lives are full).

**Free ways to keep going (no purchases):**
- **🎁 Daily gift:** claim one 💛 spare heart per day from the start screen (you can bank up to 3).
- **💛 Spare hearts:** when you're out of lives, spend one to continue the current level with 1 ❤️.
- **🎯 Second chance:** once per run, beat a harder board (current level + 3) on a tight timer to get 1 ❤️ back.

When you're out of lives and have no continues left, the run is over. Leftover seconds and par (fewest-move) solves give bonus points, and par solves in a row build a 🔥 combo. Mud blocks cost 1 second; hints cost 5.

Levels ramp up endlessly, from 2 belts and 3 moves to 6 belts and 8+ moves, and add crossing belts, wide two-belt sprays, locked paints, blocked tiles and decoy pieces. Time per move shrinks and belts get faster as you go.

## ⚔️ Duel (1v1)
- **Random matchmaking:** players waiting in the lobby are paired live through Supabase Realtime presence. Every client sorts the waiting list by id and pairs neighbours, so both sides pick each other without a matchmaking server. The pair then meets in a private room channel: the host picks the seed, both play **the same 5 boards**, and progress is broadcast live.
- **First to clear all 5 wins** (3:00 limit; otherwise whoever cleared more). If your opponent leaves, you win.
- **🤖 Robot opponent:** if nobody shows up within 10 s (or you tap *Play the robot*), you race a clearly labelled bot. Its speed adapts to your best level (easy / medium / hard): time per board = par × seconds-per-move ± 20%.
- Wins and losses are tracked on your device.

## 🏆 Weekly leaderboard
- Everyone plays **the same boards each week**: the level generator is seeded with the ISO week number.
- During a run, the HUD shows the 🎯 next player to beat, and you get a "passed!" pop when you overtake them.
- Rankings reset every **Monday 00:00 (Istanbul)**. Each player's best run counts.
- Backend: **Supabase** (Postgres + REST). Row Level Security allows public read and insert-only writes, the server assigns the week so clients can't backdate scores, there's a plausibility bound on score vs. level, and a rate-limit trigger.
- Without Supabase configured, the game runs in offline mode with a device-only leaderboard.

### Setup (5 minutes)
1. Create a free project at [supabase.com](https://supabase.com).
2. In **SQL Editor**, run [`supabase.sql`](supabase.sql).
3. In **Project Settings → API**, copy the Project URL and the anon/publishable key into the top of the `<script>` in `index.html`:
   ```js
   const LEADERBOARD={url:'https://xxxx.supabase.co',anonKey:'sb_publishable_...'};
   ```
   The anon key is safe to publish: what it can do is restricted by the RLS policies.

## Technical highlights
- **Procedural level generator:** seeded PRNG (mulberry32). The generator builds one valid solution first and derives the inventory from it, so every level is solvable, and it enforces a minimum difficulty per level.
- **BFS solver:** finds the minimum number of moves (par) and powers the 💡 hint system. State = (color of each path, remaining inventory). Placements that would add an unwanted color are pruned, because mixing is irreversible (a monotone bitmask union).
- **RYB mixing as bitmasks:** `R=1, Y=2, B=4`, so mixing is `a | b`, and `7` is mud.
- **Path tracing through crossings:** blocks are mapped through crossing columns once, then animated with smoothstep interpolation.
- **Auto turbo:** once the board is correct, the belts speed up, so there's no dead time waiting for the blocks to arrive.
- **Game feel:** particles, squash and stretch, WebAudio-synthesized SFX, haptics, a time fuse, and screen pulse plus ticking in the last 5 seconds.
- **Responsive:** switches between horizontal and vertical board layouts depending on the screen's aspect ratio; supports touch, mouse, drag and tap-to-place. English / Türkçe.

## Embed
```html
<iframe src="https://ezgerdog.github.io/mixflow/" width="420" height="760" style="border:0;border-radius:20px"></iframe>
```

Made by **Ezgi Erdoğan** · [Portfolio](https://ezgerdog.github.io) · [GitHub](https://github.com/ezgerdog)
