# A9: my review of the agent's CLAUDE.md draft (session 1), applied as exact replacements.
p = "CLAUDE.md"
s = open(p, encoding="utf-8").read()
def rep(old, new):
    global s
    assert s.count(old) == 1, ("not found once", old[:60], s.count(old))
    s = s.replace(old, new)
def cut(start, end_marker):
    a = s.index(start); b = s.index(end_marker, a) + len(end_marker)
    return a, b
# 1. wrapper paragraph and log names: run-test.sh now has GODOT_PROJECT
a, b = cut("Always through the wrapper.", "Git Bash, repo root.")
s = s[:a] + ("Always through the wrapper. Usage is `scripts/run-test.sh <file-in-tests/> <fps|realtime> [timeout-seconds]` (line 2). "
    "The project is `GODOT_PROJECT`, default `.` (line 9); it runs `--headless --path \"$project\" --script res://tests/<file>` (line 19). "
    "A number adds `--fixed-fps <n>` (line 16); `realtime` adds no fps flag (line 14). The timeout is the third argument, default 120 s (line 19). "
    "The exit status is Godot's, forced to 1 if the log has `SHADER ERROR`, `SCRIPT ERROR` or `Failed loading resource` (line 21). "
    "`GODOT=` overrides the exe path (line 11). Git Bash, repo root.") + s[b:]
a, b = cut("**Log names**", "(see *Unconfirmed*).")
s = s[:a] + ("**Log names** (`run-test.sh` lines 12, 18): `logs/<project>_<test-name-without-.gd>_<n>fps.log` (or `_realtime.log`), "
    "where `<project>` is `game` for the default `.`, else the folder name (`starter`, `solution`). Each run overwrites the log of the same name. "
    "`logs/a9-baseline.txt` and the logs committed before the wrapper change use the old names without a prefix.") + s[b:]
rep("**Teaching projects.** `teach/` does not exist yet, and these commands need the `GODOT_PROJECT` change to `scripts/run-test.sh` (brief §4.5 line 90), which is not made yet.",
    "**Teaching projects.** `teach/` does not exist yet. `teach/.gdignore` keeps the game project from scanning it (brief R1 item 3).")
# 2. F7 grep corrected by brief R1 item 1
rep('grep -n "decide(" tests/\n```', 'grep -rn "decide(" tests/\n```')
a, b = cut("  The second command, as written in the brief", "(no match).")
s = s[:a] + ("  Corrected in brief R1 item 1 (2026-12-08): the brief's original `grep -n \"decide(\" tests/` had no `-r` and searched no file "
    "(I ran it: exit 2, \"Is a directory\"; `grep -rn` exit 1). The agent that drafted this file reported running it, but its Bash call was denied. "
    "\"Prints nothing\" counts only with exit status 1 (no match); the `teach/` grep counts only once `teach/` exists.") + s[b:]
# 3. files: covers group and .gdignore (brief R1 items 2-3)
rep("adds the debug draw node), `scripts/run-test.sh` (adds `GODOT_PROJECT` only), `CLAUDE.md`.",
    "adds the debug draw node; `add_to_group(\"covers\")` on each cover it creates, brief R1 item 2), `scripts/run-test.sh` (`GODOT_PROJECT`, done), `CLAUDE.md`.")
rep("`tests/cost_ai.gd`, `teach/` (except the human-written prose above).",
    "`tests/cost_ai.gd`, `teach/` with an empty `teach/.gdignore` (except the human-written prose above).")
# 4. Unconfirmed: items settled by brief R1
lines = s.split("\n")
gone = ("- **How the AI finds cover.**", "- **`GODOT_PROJECT` in `run-test.sh`.**", "- **Nested projects.**",
        "- **The F7 grep on `tests/`.**", "- **The `fired` signal and R3.**", "- **R2 \"break the wall with 4 shells\".**",
        "- **E2 hysteresis wording.**")
kept = [l for l in lines if not l.startswith(gone)]
assert len(lines) - len(kept) == 7, len(lines) - len(kept)
s = "\n".join(kept)
rep("Checked against the code at `feff1be` plus the working tree; not guessed.",
    "Checked against the code at `feff1be` plus the working tree; not guessed. Settled by brief R1 (2026-12-08) and removed from this list: "
    "how the AI finds cover (covers group), `GODOT_PROJECT`, nested projects (`teach/.gdignore`), the F7 grep, the R3 moment, the R2 deferred tick, E2 hysteresis.")
open(p, "w", encoding="utf-8", newline="\n").write(s)
print("CLAUDE.md reviewed: OK")
