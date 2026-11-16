Make scoring production-ready.
Production-ready means one thing: a deploy or a `kubectl rollout restart` of scoring never fails a customer request.
Out of scope: scoring's Go code (another team owns it), crashes, node drains and node failures, alerts, autoscaling, security hardening.
