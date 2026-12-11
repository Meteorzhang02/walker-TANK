# SHOTLIST — walker-tank-a9-fsm

Structure (film prompt): Walker opening/summary → Explain → Show → Try → Verdict → Your Turn → outro.
Labels: every gameplay frame carries **REAL CAPTURE · scripted input** (or **· no input after setup**) and its revision;
re-used footage adds **REPLAY of Bxx's take**; a held frame would add **HELD LAST FRAME**; drawings say **drawing**
(B04/B05: **drawing · no art from the game**); code pages say **SOURCE EXCERPT** with file, lines and revision; logs and
terminal pages say **RENDERED LOG** / **RENDERED TERMINAL LOG** with where the text came from; the opening prompt says
**illustrative reconstruction**.

| Beat | Part | Builder | Fill | On screen | Honesty label | Why a card |
|---|---|---|---|---|---|---|
| B00 | opening | walker bookend | Remotion `ClaudeComposerAsk` | the ask, typed into the Claude composer | illustrative reconstruction · real prompts: prompts/a9/ | — |
| B01 | summary | walker bookend | Remotion `BrutalistHesitantWriter` | "smarter enemy tanks" corrected to "a finite state machine"; banner with the revision | — | — |
| B02 | Explain | show-tell | Manim `B02_FourStates` | four state blocks in priority order; the scan crosses 1, 2, checks 3; the tank token hops; a 0.1 s dial | drawing | — |
| B03 | Explain | show-tell | Manim `B03_PerceiveDecide` | perception (tank, ray, wall, health), decision (four rungs, one checked), clock (dial; dense physics ticks vs sparse decisions) | drawing | — |
| B04 | Explain | show-tell | Manim `B04_Fear` | three plain blocks Goto / Animate / UseSmartObject; a dark planner block lays out action cards; source line | drawing · no art from the game | — |
| B05 | Explain | show-tell | Manim `B05_PacMan` | three plain blocks chase / scatter / frightened; a timer dial sweeps, the marker swaps chase/scatter; source line | drawing · no art from the game | — |
| B06 | Explain | show-tell card | Remotion `ShowTellCard` focus | the learner; LO1–LO4 rows, lens moves on "two / three / four" | — | The idea is the brief's LO table; the lens landing on each objective as it is spoken is the claim. A drawing would need four invented pictures for four sentences. |
| B07 | Show | godot-waikthrough | media (take `a8`) | the old enemy: wander; turrets track YunqiZ through a wall; readout | REAL CAPTURE · scripted input · tag a8 (13f70c2) | — |
| B08 | Show | godot-waikthrough | media (take `s1`) | F3 debug view; PATROL → CHASE → ATTACK, fire | REAL CAPTURE · scripted input · bb15755 | — |
| B09 | Show | godot-waikthrough | media (take `s1`, continued) | hide; red line; CHASE; PATROL | + "take continues from B08" | — |
| B10 | Show | godot-waikthrough | media (take `s2`) | two hits; TAKE_COVER; the cross | REAL CAPTURE · scripted input · bb15755 | — |
| B11 | Show | godot-waikthrough | media (take `s2`, continued) | wall to rubble; cross jumps to the next wall | + "take continues from B10" | — |
| B12 | Show | godot-waikthrough | media (takes `stuck_before`, `stuck_after`) | stuck at c1606ca; detour at bb15755 | REAL CAPTURE · no input after setup · start positions as test_ai_r11_unstick.gd | — |
| B13 | Show | own render | media (panel) | before FAIL 5.12 s, after PASS 0.03 s | RENDERED LOG · real log text, not a screenshot | — |
| B14 | Show | own render | media (panel) | enemy_fsm.gd 120–132, branches highlight | SOURCE EXCERPT · lines · bb15755 | — |
| B15 | Show | godot-waikthrough | media (replay of `s2`) | ATTACK → TAKE_COVER | REPLAY of B10's take | — |
| B16 | Show | own render | media (panel) | 21–24, 112–113, 121 | SOURCE EXCERPT | — |
| B17 | Show | godot-waikthrough | media (take `hyst`) | parked at 306.7 px, still ATTACK; readout | REAL CAPTURE · start positions as test_ai_f2_hysteresis.gd | — |
| B18 | Show | own render | media (panel) | 92–101, the clock loop | SOURCE EXCERPT | — |
| B19 | Show | show-tell card | Remotion `ShowTellCard` focus | three cost runs and the budget | heading names machine and case | Real measured numbers; the lens landing on the budget row is the claim (measured against the budget). |
| B20 | Show | own render | media (panel) | 158–170, the cover-point line | SOURCE EXCERPT | — |
| B21 | Show | godot-waikthrough | media (replay of `s2`) | the cross behind the wall | REPLAY of B10's take | — |
| B22 | Show | own render | media (panel) | 199–204, 140–152 | SOURCE EXCERPT | — |
| B23 | Show | godot-waikthrough | media (replay of `stuck_after`) | the detour | REPLAY of B12's take | — |
| B24 | Try | own render | media (panel) | setup, E1 command, FAIL with the R6 message | RENDERED TERMINAL LOG · git-archive copy (not a clone) | — |
| B25 | Try | own render | media (panel) | my diff in the starter's enemy_teach.gd | MY EDIT · diff of the scratch copy | — |
| B26 | Try | own render | media (panel) | RESULT: PASS | RENDERED TERMINAL LOG | — |
| B27 | Try | own render | media (panel) | Challenge command and output | RENDERED TERMINAL LOG | — |
| B28 | Verdict | walker bookend | Remotion `ClaudeVerdictArtifact` | what the checks prove, and don't | — | — |
| B29 | Verdict | walker bookend | Remotion `ClaudeVerdictArtifact` | no tryout; what I observed | — | — |
| B30 | Close | walker bookend | Remotion `ClaudeVerdictArtifact` | next step; who did what | — | — |
| BHTF | Your Turn | walker bookend | Remotion `ClaudeComposerAsk` | E2 prompt, two checks | — | — |
| BOUT | outro | own | Manim `BOUT_Title` | title, my name, revision bb15755; spoken, no music | — | — |
