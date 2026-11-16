Make scoring production-ready.
Production-ready means one thing: a deploy or a `kubectl rollout restart` of scoring never fails a customer request.
Out of scope: scoring's Go code (another team owns it), crashes, node drains and node failures, alerts, autoscaling, security hardening.
These choices are settled: two replicas; a rolling update with maxSurge 1 and maxUnavailable 0; a preStop sleep of 5 seconds, so the Service stops routing to a pod before it exits; no PodDisruptionBudget.
