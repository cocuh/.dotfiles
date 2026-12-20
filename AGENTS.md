# Agent instructions

This repository is **public**. Anything pushed here — commits, branch names,
PR titles and bodies, review comments — is published immediately and may be
cached or indexed even after deletion.

## Commits, pull requests, and pushes

- Committing locally needs no approval. After making a requested change,
  commit it on a topic branch (not on `master`) without asking first.
- Do not run `git push`, `gh pr create`, or any other command that publishes
  to GitHub until the owner has approved it in the conversation.
- Before creating a PR, show the owner the branch name, PR title, and PR body
  as a draft, and wait for approval. Approval for one PR does not cover the next.
- Being asked to "fix X" or "make a change" is not approval to push or open a PR.

## Confidential and private information

Do not write any of the following into commit messages, PR titles/bodies,
comments, or committed files:

- Employer, client, or project names, and internal hostnames, URLs, or IPs
- Usernames, email addresses, or paths that reveal them beyond what the repo
  already contains
- Tokens, keys, passwords, or anything read from environment variables,
  credential files, or logs
- Details of the owner's work environment seen while working (logs, command
  output, other repositories)

Describe changes in terms of what the config does, not where or for whom it
is used. When unsure whether something is sensitive, leave it out and ask.

## Comments in config files

Comment only on what the code cannot show, such as why a choice was made.
Do not restate the code or explain usage.
