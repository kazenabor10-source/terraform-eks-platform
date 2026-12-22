# 2. Separate directories and state for each environment

**Status:** accepted

## Context

Dev and prod can share one configuration through workspaces, or have separate root directories.

## Decision

Each environment has its own directory and its own state key. Shared logic lives in `modules/platform`.

Locking uses the S3 backend's native lock file, so there is no DynamoDB table to run.

## Consequences

- A command run in the dev directory cannot change prod.
- Differences between environments show up in a normal diff.
- A little wiring is repeated. That is cheaper than one mistaken `workspace select`.
