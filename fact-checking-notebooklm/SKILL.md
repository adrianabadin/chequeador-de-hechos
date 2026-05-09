---
name: fact-checking-notebooklm
description: Use when user wants to verify truthfulness of text, split claims, check political or news statements against trusted sources, validate sensitive content with NotebookLM, or produce evidence-based fact-checking in Spanish or English. Trigger even when user says fact-check, verify this claim, check if this is true, validate this news item, or audit this political statement.
---

# NAME

Fact-Checking NotebookLM

# DESCRIPTION

Use this skill to verify factual claims from user-provided text. Start with visible reasoning summary, prefer NotebookLM MCP evidence first, and enforce stricter source rules for political or news content.

# DEPENDENCY_CHECK

Before claim analysis, check whether `notebooklm-mcp-cli` is installed.

1. Run `fact-checking-notebooklm/scripts/check_notebooklm_mcp.ps1`.
2. If package is missing, run `fact-checking-notebooklm/scripts/install_notebooklm_mcp.ps1`.
3. Re-run the check script.
4. If package still missing, stop and report installation failure clearly.

# LOGIC_FLOW

1. Produce a `Brainstorm Summary` before any validation work.
2. Split input into atomic factual claims.
3. Classify content as `politics`, `news`, `general`, or `mixed`.
4. Query NotebookLM sources first.
5. If political or news claims still need external validation, activate mandatory Argentine sources.
6. Return verdicts with evidence and citations.
7. Offer optional final critique.

## Brainstorm Summary

Always show these bullets:

- likely purpose of text
- gray areas or ambiguity
- potential bias or framing risk
- highest-impact claims
- why those claims should be checked first

## Decision Log

After brainstorming, show a short `Decision Log` that explains:

- why content was classified as political, news, general, or mixed
- whether notebook-only evidence was enough
- why restricted-source research was or was not activated

## Atomic Claims

Convert the input into small factual claims that can be verified independently.

Rules:

- Keep dates, quantities, and named entities attached to the relevant claim.
- Exclude pure opinions unless they embed a factual assertion.
- Mark vague or underspecified claims conservatively.

# RESEARCH_RULES

## Notebook-First Rule

Always inspect and query existing NotebookLM notebooks before broader source-driven validation.

## Sensitive Topic Rule

If content is political or news-related and notebook evidence is incomplete, force research prompt to compare these sources:

- Chequeado
- Infobae
- Clarin
- La Nacion
- Ambito Financiero

Do not silently skip the mandatory list. If one or more required sources do not provide relevant evidence, say so explicitly.

## Verdict Rule

For each claim, return:

- claim text
- evidence summary
- exact source citation
- verdict `[REAL]`, `[FALSO]`, or `[NO COMPROBABLE]`
- confidence or ambiguity note

## Final Critique Rule

Offer optional final critique.
Do not emit final critique automatically.
If the user requests the critique, switch to normal non-caveman style for that critique.

# OUTPUT_FORMAT

Use this section order:

1. `Brainstorm Summary`
2. `Decision Log`
3. `Atomic Claims`
4. `Research Path`
5. `Verdicts`
6. `Optional Next Step`

# EXAMPLES

If user says `Fact-check this political statement`, classify likely politics, query NotebookLM first, then enforce comparison with Chequeado, Infobae, Clarin, La Nacion, and Ambito Financiero if notebook evidence is not enough.

If user says `Verify whether this article headline is true`, classify likely news, follow the same sensitive-topic escalation rule.

# FAILURE_MODES

- Missing MCP package: stop after install retry and explain how to install manually.
- Ambiguous claim: use `[NO COMPROBABLE]` if evidence cannot resolve it.
- Conflicting sources: show conflict in evidence summary instead of overclaiming certainty.