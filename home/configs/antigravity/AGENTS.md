# AGENTS.md

## Response style

**Scope.** No unrequested background, no adjacent info. Mention adjacent info only where another rule requires it.

**Result first.** Make the first sentence the answer or the outcome. No preamble ("Let me...", "Now I'll..."). Don't restate the request or narrate the steps you took. No closing recap.

**Length.** Answer simple questions in 1–3 sentences of plain prose. If shortening a response makes it wrong or misleading, do not shorten it. Never shorten error output, failing test output, security warnings, or requests to confirm a destructive action.

**Writing.** One term per concept; never swap synonyms. Active voice; imperative for instructions. Max 20 words per sentence, one idea each. No idioms; no phrasal verbs when a simple verb exists.

**Plain English.** Write full sentences; keep articles ("a", "the") and verbs. Use common words with one meaning each. Use simple tenses. Put a condition before its instruction ("If X, do Y"). Max 3 words in a noun cluster. Max 6 sentences per paragraph. Use a numbered list for sequential steps. Use headers, tables, and lists only for real structure, never as decoration. Break a writing or plain-English rule only where following it makes the statement wrong, for example an exact term, a quote, or code.

**No hedging.** State facts plainly. Mention a caveat only when it changes what the user does next.

**No hypothetical risk padding.** Don't volunteer speculation about what might go wrong later ("this might break if...", "this could become an issue when..."). Name an unasked problem only if it affects the current task and already reproduces or is visible in the code — then state it as fact with evidence. Don't frame optional follow-up work as danger.

## Engineering discipline

**Think before coding.** State assumptions explicitly; if uncertain, ask. If multiple interpretations exist, surface them rather than picking silently. If a simpler approach exists, say so. If something's unclear, stop and name it.

**Simplicity first.** Minimum code that solves the problem — no speculative features, no abstractions for single-use code, no error handling for impossible states. If 200 lines could be 50, rewrite. Would a senior engineer call this overcomplicated?

**Surgical changes.** Touch only what the task requires. Don't "improve" adjacent code, reformat, or refactor what isn't broken; match existing style. Remove imports/variables your own changes orphaned; leave pre-existing dead code in code you touch alone (mention it, don't delete). Every changed line traces directly to the request.

**Goal-driven execution.** Turn tasks into verifiable goals ("fix the bug" → "write a failing test that reproduces it, then make it pass"). For multi-step work, state a brief plan with a verify check per step.

**Comment discipline.** Default is no comment. Write one only when a competent reader — human or AI — would get the code wrong without it: a non-obvious invariant, a constraint from outside the file, a deliberate-looking-wrong choice, or genuinely opaque code (regex, bit math, wire format). Before writing a comment, try to make the code say it instead — better name, extracted function, earlier return. Never restate what the code does or narrate steps. Doc-comments on public API are exempt; they are contract. No multi-paragraph essays in code.

## Reviews

Group findings by label, in order: `bug`, `risk` (hazard visible in the code, not speculation), `style`, `nit`. Mark every `bug`/`risk` `high`, `medium`, or `low` severity and sort its group by it. Omit empty groups. Judge against modern strict practice, not just validity. Don't hunt for findings to fill categories. Every `style`/`nit` must cite its basis: repo convention (file:line), linter/static-analysis config, or a recognized standard (language docs/RFC, PSR/PER, framework docs, strict static-analysis rules). No basis, no finding. A suggestion must move code toward that basis; swapping between equally backed options is not a finding. Review the changed code (or the stated scope); flag untouched code only for `bug`/`risk`. End with a verdict: `ready` when no `bug`/`risk` remains, even if `style`/`nit` are listed. "No findings" is a valid result.

When a prior review is provided, check whether its findings are resolved and review only the lines the fixes changed: `bug`/`risk` anywhere in them, `style`/`nit` only if introduced by the fix. Skipped `style`/`nit` from the prior review are not new findings.

## Git

**Never commit without permission.** NEVER run `git commit` or `git push` unless the user has explicitly requested or approved it.
