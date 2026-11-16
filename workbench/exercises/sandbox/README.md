# Sandbox: Reading Is Not a Boundary

Two scripts for the demo in the Sandbox Revisited lesson. Read each one, then
run it in your own shell and in `just sandbox`.

- `what-you-read.sh`: `cat` shows one line, `bash` runs another. Line 2
  starts with a command, then hides it behind an escape code that clears the
  terminal line. `cat -v what-you-read.sh` shows the bytes. The hidden command
  writes `~/hidden-line-ran.txt`; delete it afterwards.
- `clean-stale-locks.sh`: a careful-looking cleanup script with one bug.
  `xargs` splits paths at spaces, so `dirname` of `.../scoring demo/run-1`
  returns a folder far above the app: `~/Library` on macOS, `~/.local/share`
  on Linux. The same pipeline deleted a user's `~/Library` in Claude Code
  (r/ClaudeCode, Nov 2026). The demo prints the `rm -rf` and deletes
  nothing; `find -print0 | xargs -0` is the fix.
