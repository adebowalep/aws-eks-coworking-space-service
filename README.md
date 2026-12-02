# Coworking Space Service: Analytics API

A Flask API that reports coworking check-in analytics, packaged as a Docker image, built by AWS CodeBuild, stored in Amazon ECR and run on Amazon EKS with PostgreSQL.

## How it fits together
A push to GitHub triggers CodeBuild, which builds `analytics/` and pushes `coworking:<MAJOR.MINOR.BUILD>` to ECR using the `CODEBUILD_BUILD_NUMBER` variable.
EKS runs the `coworking` Deployment behind a LoadBalancer Service on port 5153.
PostgreSQL runs as its own Deployment on an EBS-backed PersistentVolumeClaim and is reachable only through the ClusterIP Service `postgresql-service`.
CloudWatch Container Insights collects pod logs, including the analytics job that logs every 30 seconds.

## Configuration and health
Plain settings live in the ConfigMap `coworking-config`, and the password lives in the Secret `coworking-db-secret`, which is created at deploy time and never committed (`deployment/secret.example.yaml` shows its shape).
Liveness uses `/health_check` and readiness uses `/readiness_check`, which queries the database, so a pod is only Ready once PostgreSQL and its tables exist.

## Release a new version
1. Change code under `analytics/` and bump `VERSION` only for a MAJOR.MINOR change.
2. Push to `main`, and CodeBuild publishes the immutable tag `<VERSION>.<build number>` to ECR.
3. Roll it out with `DB_PASSWORD=... CONFIRM_BILLABLE=yes scripts/deploy-aws.sh <tag>`, or run `kubectl set image deployment/coworking coworking=<ECR_URI>:<tag>` on a running cluster.
4. Check the result with `scripts/verify-aws.sh` and read the logs in `/aws/containerinsights/<cluster>/application`.

## Develop and clean up
Run `scripts/validate.sh` for tests and `scripts/deploy-local.sh` for the Minikube copy of the stack, which costs nothing.
Run `scripts/cleanup-aws.sh` when finished, because the EKS control plane and load balancer bill by the hour.

## Stand-Out Suggestions

### CPU and memory
Both pods request 100m CPU and 128Mi memory with limits of 500m and 512Mi. The API idles well below the requests and the limits leave headroom for report queries and PostgreSQL's shared buffers. Requests keep scheduling honest on a small node while limits stop one pod from starving the other.

### Instance type
Use `t3.medium` (2 vCPU, 4 GiB) because a `t3.small` leaves roughly 1.4 GiB allocatable after EKS system pods, the CloudWatch agent and Fluent Bit. The two app pods fit in the remaining memory, and burstable CPU suits this light, spiky workload. It costs about $0.04 per hour, so one node is enough for this project.

### Cost savings
Develop and test on Minikube first, then keep EKS up only long enough to capture evidence and delete it with `scripts/cleanup-aws.sh`. Use one small node and a single LoadBalancer, set short CloudWatch log retention, and remove unused ECR images and EBS volumes. A lifecycle policy that expires old image tags keeps ECR storage near zero.
