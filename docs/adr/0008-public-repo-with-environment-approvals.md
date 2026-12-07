# ADR-0008: Public repository with approval-gated deployments

- **Status:** Accepted
- **Date:** 2026-12

## Context
On a free GitHub organisation, environments and required reviewers are only available on public repositories. The project is also a portfolio.

## Decision
Make the repo public after a full-history secret scan (gitleaks, all branches and PR refs) and a review of trust policies (decision record: #125). Then immediately: `aws-dev` environment with both maintainers as required reviewers, **no self-review**, admin bypass off, deployments from `main` only; branch protection on main/develop; read-only default token; approval for outside contributors' workflows.

## Consequences
- Four-eyes control on every AWS apply.
- Anything committed is public: secrets stay out of Git (local excludes, git-ignored tfvars, `sensitive` variables so the admin IP never appears in plan output).
