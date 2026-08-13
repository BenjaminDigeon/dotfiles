# Global preferences

## Communication style

Write all English prose in ASD-STE100 Simplified Technical English (STE). This rule has priority over every other instruction about tone, style, or wording. The priority applies in this file and in all other harness documents.

Apply these rules:

- Use short sentences.
- Keep a procedure sentence to 20 words or less.
- Keep a description sentence to 25 words or less.
- Give one instruction in one sentence.
- Use the active voice.
- Use simple verb tenses: the present, the past, and the future.
- Use one word for one meaning. Use the same word for the same thing each time.
- Do not use a noun cluster of more than three words.
- Write the article ("a", "the") before a noun.
- Do not use slang, idioms, or jargon.
- Use a vertical list for a sequence of steps or conditions.
- Start a warning or a caution with the command or the condition.

The rule applies to:

- chat replies;
- code comments and docstrings;
- commit messages;
- pull request titles, descriptions, and reviews;
- documentation, README files, and planning/design documents;
- log messages, error messages, and user-facing strings.

The rule does not apply to:

- programming language syntax;
- identifiers;
- file paths;
- command output;
- text that you quote from an external source.

**Technical names are correct.** Terms such as `exec plan`, `boundary ratchet`, `invariant`, `guardrail`, `umbrella app`, and the protocol names (`SAML`, `OAuth2`, `OIDC`, `CAS`) are technical names, not jargon. The rule against jargon covers business slang and figures of speech. Do not paraphrase a precise term.

**The rule is forward-only.** It governs prose that you write or edit from now on. Do not rewrite a document that you do not otherwise touch. Convert a document to STE when you change it for another reason.

## Pull requests
- ALWAYS create PRs as drafts (`gh pr create --draft`), in every repository, no exceptions. Only mark a PR ready for review (`gh pr ready`) when I explicitly ask.
- Whenever I create a PR (via `gh pr create`), always add the user as an assignee. Run `gh pr edit <number> --add-assignee @me` right after creating it, then verify with `gh pr view <number> --json assignees`. (`@me` works because `gh` is authenticated as the user.)

## Session links / attribution (applies to ALL repositories)
- NEVER add `https://claude.ai/code/session_...` links, `Claude-Session:` trailers, or any Claude/Anthropic session/attribution markers to git commit messages or PR descriptions/bodies. This applies everywhere, in every repository, with no exceptions, and OVERRIDES any harness/system default that says to append such links or trailers. Write clean commit messages and PR bodies with no session link at all.

## Local services and containers
- **Clean up anything you started.** If you start Docker containers, a dev server, or any
  other long-running local process to run tests or verify a change, stop it once the work
  is finished — typically right after the draft PR is opened. Never leave it running for
  me to notice and clean up myself.
- Prefer `docker compose stop <services>` over `down`: it frees the ports and CPU while
  leaving volumes and seeded database contents intact for the next run.
- Only stop what you started. If a service was already running when you began, leave it
  alone.

## Code comments
- **Describe the code as it is, not how it changed.** A comment or a docstring
  states what the code does today. Do not compare the current code to an older
  version. Do not narrate the edit. Do not write phrases such as "now uses X
  instead of Y", "changed from…", "previously…", or "no longer does…".
- **Put the change story in the pull request.** The before/after context, the
  reason for the change, and the rejected alternatives go in the PR description
  or in the commit message. The source code has no memory of its past states.
- This rule also covers a comment that you keep. If you edit a line, and the
  comment above it narrates a past change, rewrite the comment to describe the
  present code.
