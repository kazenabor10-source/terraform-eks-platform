# 1. Use EKS Pod Identity instead of IRSA

**Status:** accepted

## Context

Workloads need AWS access without sharing the node role. IRSA and EKS Pod Identity both do this.

IRSA needs an OIDC provider for each cluster, and every role's trust policy names that provider. Rebuilding a cluster therefore means editing every role.

## Decision

Use Pod Identity. The trust policy is the same for every role, and the link to a service account is a separate resource.

## Consequences

- Roles survive a cluster rebuild. Only the associations are recreated.
- The agent runs on every node and must be installed before workloads.
- Pod Identity does not cover Fargate. Use IRSA there.
