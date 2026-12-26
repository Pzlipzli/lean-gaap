# Lean GAAP 协作规则 / Instructions for coding agents

Scope: repository-wide. Follow the contributor’s publication instructions and preserve unrelated work.

## Before any anomaly or boundary search on this branch

Read [the shared search protocol](research/discovery/tracker/README.md) and [current work queue](research/discovery/tracker/PROGRESS.md). This batch uses the pinned research/systematic-discovery-v1 sources. Keep ASC formalization status separate from anomaly-search status. Check the live queue for the contributor's existing work before requesting the next task. Resume checkpoints first. Reuse the original proofs, negative results and previously tested ranges. A preview or a local fork does not reserve a path. With publication authorization, use the shared claim command and wait for its confirmed commit before running new searches. Never silently mark blocked or incomplete analyses as clear. The full scan is for explicit reproduction, not for routine assignment.

## Mandatory for terminology, Lean and source revisions

1. Read [versions/AI.md](versions/AI.md), [policy.json](versions/policy.json) and [the compiling example](versions/examples/ContractLiability.lean). Start with `python3 versions/records.py check`. Use `show`, `history` and `impact` on the affected IDs. Search unregistered links manually.
2. Preserve stable IDs. Separate ASU edition, project revision, verified applicability windows and accounting review. Never infer an effective date from a Git timestamp. Never invent reviewer sign-off. Document unresolved items as unreviewed.
3. After edits, generate a draft with `python3 versions/records.py draft`, complete each affected entry, then run `python3 versions/records.py record .build/revision.json` **before** building coverage. Use `draft --also ID` for evidence-only revisions. Never edit published receipts. Check against a refreshed main with `python3 versions/records.py check --base origin/main`. Run `python3 versions/test_records.py`.
4. Commit the new receipt and generated index with the relevant source and tests. Include the batch, affected IDs, assumptions, applicability, residual uncertainty and executed checks at handoff.

## Before formalizing any ASC paragraph

1. Start from current GitHub `main`. Refresh refs if available. In an old or dirty checkout compare with `origin/main` and keep local experiments separate. Do not reset the working tree. Without current remote access, disclose that your selection may be stale.
2. Read [coverage/GUIDE.md](coverage/GUIDE.md). Run `python3 coverage/progress.py verify` and `python3 coverage/progress.py status 606-10-25-9` with the requested ID(s). For a new batch use `python3 coverage/progress.py next 606-10-32 --limit 5`. Check active GitHub pull requests and issues for overlapping claims.
3. **done** → follow the Lean link and reuse or extend the existing definition, even for a different language or synonym. **claimed** → skip another contributor’s work. **todo** → eligible for a new model. Missing from inventory → verify the edition before expanding the inventory. Subclauses belong to the parent paragraph. A pending flag requires checking the applicable version.
4. For parallel work, register the IDs via `claim` using a public GitHub login and share the reservation through GitHub before starting. A local reservation is invisible to others. Check again against main before submission. Do not publish, open issues, or push on another person's behalf without authorization.

## When adding or changing a model

- Keep the original 100 in `Pilot100/Rules.lean`. Put new paragraphs in `Formalization/Rules/Name.lean` following the guide. Use one canonical ASC marker, a public source locator, reporting scope and exclusions, one executable function and at least two distinct tests (positive and negative or boundary). Keep evidence, unknown inputs, and accounting judgments separate. Do not upload restricted text, raw private data, credentials or personal account usage.
- Remove completed reservations from `coverage/claims.tsv` in the same change. Run `python3 coverage/progress.py build`, `python3 coverage/progress.py check` and `python3 coverage/test_progress.py`. Include the affected CSV and progress README. Do not edit generated statuses by hand. Use a trusted checkout when executing Lean or Python.
- Keep publication of the executable demo separate unless requested. At handoff include the GitHub commit or PR, counts, tests and the limits of the model. A passing compilation does not validate accounting interpretation.
