# Verification record, 2026-12-03 (times UTC; transcribed from CloudShell output)

- EKS `coworking-cluster`, Kubernetes 1.36, 1 x t3.medium: ready 02:34:47.
- PVC `postgresql-pvc` Bound (1Gi, gp2/EBS). Seed files 1-3 applied with ON_ERROR_STOP=1.
- Image `coworking:1.0.2` deployed; both pods 1/1 Running, 0 restarts.
- Via the public load balancer, port 5153:
  - /health_check 200 `ok`
  - /readiness_check 200 `ok`
  - /api/reports/daily_usage 200 `{"2023-02-07":40,"2023-02-08":202,"2023-02-09":179,"2023-02-10":158,"2023-02-11":146,"2023-02-12":176,"2023-02-13":196,"2023-02-14":142}`
  - /api/reports/user_visits 200 (per-user visits and joined_at)
- Pod log: 0 lines matching error/traceback/exception, 17 scheduled-job lines.
- `kubectl top pods`: coworking 1m / 62Mi, postgresql 17m / 36Mi.
- Cluster deleted 02:59:26. Afterwards: no EKS clusters, EC2 instances, EBS volumes, load balancers, NAT gateways, Elastic IPs or coworking CloudFormation stacks. Container Insights log groups deleted. See `cleanup-verified.png`.
