# Cost estimate (approximate; re-check current AWS pricing and your remaining Cloud Lab budget before deploying)
| Item | Rate (us-east-1, approx.) | 8-hour session |
|---|---|---|
| EKS control plane (standard support) | $0.10/h | $0.80 |
| 1x t3.medium | $0.042/h | $0.34 |
| Classic/Network load balancer | ~$0.025/h + data | $0.20 |
| EBS gp2 1 Gi + node root volume | ~$0.10/GB-month | <$0.05 |
| CodeBuild general1.small | $0.005/min | ~$0.05 per build |
| CloudWatch logs/Container Insights | ingestion ~$0.50/GB | <$0.50 |
| **Total** | | **~$2-3** |
A cluster left running for a week would cost ~$25 and exhaust the budget: delete it after collecting evidence.

## Actual session (2026-12-03)
The cluster existed for about 42 minutes (02:17-02:59 UTC). At the rates above that is roughly $0.15, plus cents for two or more CodeBuild runs; this is an estimate, not a billed figure - check the Udacity Cloud Resources tab.
