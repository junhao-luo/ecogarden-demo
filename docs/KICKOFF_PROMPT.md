# Kickoff prompt for Claude Code

Open a terminal in this folder, run `claude`, and paste the text below as your first message.

---

Read `CLAUDE.md`, `docs/SPEC.md`, `docs/DESIGN.md` and the images in `design/reference/`. Then execute the plan in `docs/superpowers/plans/2026-12-13-ecogarden-demo.md` task by task with the superpowers:executing-plans skill.

Rules for this session:
- Start with Task 1. After each task, run the tests, commit, push to `main`, and tell me the Vercel preview status before starting the next task.
- Do not overwrite the kit files listed in Task 1 Step 1.
- When a step is marked **Human step** (Firebase setup, Gemini model, emission factors, real photos), stop and give me exact click-by-click instructions, then wait.
- Use free services only, as in CLAUDE.md.
- If Flutter is not installed on my machine, tell me how to install it on my OS before Task 1.
