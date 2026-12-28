# Step by step: choose your path

There are two ways to run the agents. Pick one; each guide takes you **from an empty computer to a verified theorem and on to the next one**, with the exact command and the expected result for every step.

| | **Path 1 — Interactive** | **Path 2 — Unattended relay** |
|---|---|---|
| Guide | **[GUIDE-1-INTERACTIVE.md](GUIDE-1-INTERACTIVE.md)** | **[GUIDE-2-RELAY.md](GUIDE-2-RELAY.md)** |
| Agents | one: Claude Code **or** Codex | Claude Code **and** Codex (optionally Gemini), one after the other |
| Plans you need | one (Claude Max, or ChatGPT/OpenAI with Codex) | both (plus Google AI Pro/Ultra for Gemini) |
| How you give it work | you paste prompts ([PROMPTS.md](../prompts/PROMPTS.md)) | `bash scripts/campaign.sh <stage>` then `bash scripts/relay.sh` |
| Can it ask you questions | yes | no: it decides and logs, or writes `source/blocker.md` and stops |
| Usage limit hit | you wait for the reset (or switch agents by hand) | the other agent takes over automatically |
| Stops | when you stop it, or at a milestone | by itself at each milestone |
| Best for | the first time, learning the workflow, papers you want to follow closely | long proof campaigns while you are away |

**Not sure?** Start with Path 1 and Claude Code for your first paper. You can switch to Path 2 later in the same project: do Path 2, Steps 7, 14 and 17 (install Codex, its skills, and run `setup_relay.sh`), then continue from its Part C.

Both paths share Part A (computer) and Part B (project); they differ in how the agent is installed and run.
