# A9: CLAUDE.md headless fact corrected after brief R2 item 1 (physics stays 60 Hz under --fixed-fps).
p = "CLAUDE.md"; s = open(p, encoding="utf-8").read()
old = "round(fps / 30), so 1 tick at 30, 2 at 60, 5 at 144."
assert s.count(old) == 1, s.count(old)
s = s.replace(old, "2 physics ticks at every --fixed-fps (brief R2 item 1).")
old2 = "- `Input.parse_input_event` is buffered:"
assert s.count(old2) == 1
s = s.replace(old2, "- `--fixed-fps` pins the rendered frame rate only; physics stays at 60 ticks per second, delta 1/60 (`logs/game_test_anim_states_30fps.log`, `_144fps.log`: \"physics ticks per second = 60\"; brief R2 item 1).\n" + old2)
open(p, "w", encoding="utf-8", newline="\n").write(s); print("CLAUDE.md R2 fix: OK")
