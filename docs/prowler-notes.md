# Prowler scan notes

Prowler (open source, pinned to version 5.50.0 in its own Python virtual environment) scans a real AWS account for security problems. Checkov scans code before it is built, and Prowler scans what already exists. The reports are kept on my own computer and never in this repo, because they describe a real account.

## Scope
- Region: `us-east-2` only. My lab account is inside an AWS Organization with a region rule, and other regions return an explicit deny.
- Permissions: I attached the AWS-made read-only policies `SecurityAudit` and `ViewOnlyAccess` to my lab user for the scan only, and removed them after.
- Before I trusted the simulator, I learned that it needs the same context as the real request: without the region, the region rule produced misleading `explicitDeny` results.

## Result of the first scan
77 failed, 81 passed. Failed by severity: 1 critical, 7 high, 44 medium, 25 low. A small lab account fails many checks for services it does not use, so I read the critical and high ones first and decided on each one.

## Decisions

| Finding | Decision | Reason |
|---|---|---|
| Critical: an AWS-managed admin policy is attached | Reported, not changed | It is attached only to a service role that only an AWS service can assume. I did not create it and I do not know what depends on it. |
| Confused deputy: that role's trust policy has no condition | Reported, not changed | AWS recommends `aws:SourceAccount` and `aws:SourceArn` conditions, but I need the application ID from the owner. |
| Account-level S3 Block Public Access was off | **Fixed and verified** | Turned on all four settings and checked with `aws s3control get-public-access-block`. A re-scan of S3 showed 0 critical or high findings. |
| Long-lived access key on my lab user | Accepted for now | One key, about two weeks old, narrow policy, MFA on the user. Plan: rotate every 90 days, and move to SSO or MFA role sessions. |
| Hardware MFA not used | Skipped | A hardware key costs money, and app-based MFA is enabled. |
| Config delegated admin, root credentials management | Organization-controlled | Set at organization level, not in my account. |
| Network ACL allows inbound from anywhere | To review | Part of the networking work. |
| 15 CloudWatch alarm checks | Skipped as a group | A lab with no alarms. |

## How to repeat it
```bash
python3 -m venv ~/prowler-env && source ~/prowler-env/bin/activate
pip install prowler==5.50.0
prowler aws --region us-east-2 --output-formats html csv --output-directory ~/prowler-reports
```

## Limits
- One small lab account, one region.
- I did not fix findings that belong to the organization or that I do not understand. I documented them instead.
