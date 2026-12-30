# AGENTS.md

Read [`README.md`](README.md) before structural changes.

## Rules for agents

* No comments: a comment that seems needed means the design is wrong. Only `# vX.Y.Z` pin comments and tool
  directives (`#MISE`, `#USAGE`, `# shellcheck`, `# yaml-language-server`, shebangs) stay. The `description` fields
  of `values.schema.json` document the values.
* Never push a release tag nor publish a chart: a person does it. A published version never changes.
* One folder per chart, `charts/<chart>/`, with its own version. Bump it in every pull request that changes what
  the chart packages.
* Every behaviour of a chart has a unit test in its `tests/`.
* Public repository: never write employer or client names, nor words that label a context as work or
  personal. Before each commit, check `git grep` for them.
* Pin every tool in mise (with lockfile) and every GitHub Action and pre-commit hook by commit SHA with a version
  comment.
* Conventional commits; pre-commit hooks must pass, never `--no-verify`.
* Work is tracked as [infra issues](https://github.com/gsuquet/infra/issues).
