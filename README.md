# Terraform Remote State, State Locking and VPC Peering

Region: ap-southeast-1 (Singapore)

## Structure
- `backend/` : S3 bucket and DynamoDB table (local state)
- `main/` : two VPCs, peering, security groups, EC2 (S3 backend)
- `modules/vpc/` : reusable VPC module
- `evidence/` : command outputs

## Force-unlock
A stale lock was created by killing `terraform apply`, then released with `terraform force-unlock`.

![force-unlock](evidence/06-force-unlock.png)

## Evidence
| Item | File |
|---|---|
| DynamoDB table (LockID) | [02-describe-table.json](evidence/02-describe-table.json) |
| S3 versioning and state object | [05-versioning.json](evidence/05-versioning.json), [05-state-object.json](evidence/05-state-object.json) |
| Lock error and lock item | [04-lock-error.txt](evidence/04-lock-error.txt), [04-lock-scan.json](evidence/04-lock-scan.json) |
| Stale lock | [06-stale-lock.txt](evidence/06-stale-lock.txt) |
| Peering and routes | [07-peering.json](evidence/07-peering.json), [07-route-tables.json](evidence/07-route-tables.json) |
| Instance types | [07-instances.txt](evidence/07-instances.txt) |
| Ping both ways | [A to B](evidence/08-ping-a-to-b.txt), [B to A](evidence/08-ping-b-to-a.txt) |
| Route removed / restored | [fail](evidence/09-ping-fail.txt), [restored](evidence/09-ping-restored.txt) |
