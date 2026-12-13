# Brick World

A 3D brick-building game (creative and survival) in one file: `index.html`.
Plain HTML/JS with Three.js r128 loaded from cdnjs and its post-processing add-ons from jsdelivr.
There is no build step and no server.

## Deploying

- The game is live at http://brick.lan. `main` on the `pi` remote is what everyone plays.
- After every change that works: commit with a clear message (as `coconutzombie`), `git push pi main`,
  then `git push origin main` (GitHub: https://github.com/coconutzombie/brick-world).
  The Pi push should reply `Live on http://brick.lan -> <commit>`.
- Then check that http://brick.lan serves the new version.
- If a change isn't working yet, don't push it. Tell the user why instead.
- A Stop hook (`.claude/hooks/check-deployed.ps1`) flags uncommitted or unpushed work.
