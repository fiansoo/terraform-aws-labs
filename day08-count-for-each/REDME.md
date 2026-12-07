# Day 08: `count`, `for_each`, and `for` Expressions

Practicing iterative resource creation, dynamic outputs, and Terraform state behavior on AWS (`eu-north-1`) with S3 buckets.

## What Was Covered

### 1. `count` (List / Index-Based Iteration)

- Used `count = length(var.buckets_list_names)` to provision multiple S3 buckets from a list variable.
- Accessed elements by position with `var.buckets_list_names[count.index]` and recorded the index via `count = count.index` in tags.
- **Trade-off to keep in mind:** Because `count` indexes resources by position (`0`, `1`, ...), removing or reordering an item earlier in the list shifts indices and can cause unnecessary recreation or replacement of downstream resources.

### 2. `for_each` (Set / Key-Based Iteration)

- Used `for_each = var.buckets_set_names` with a set of bucket name prefixes and `bucket_prefix = each.key`.
- Even when given a `set(string)`, Terraform represents a `for_each` resource collection internally as a **map of resource objects** (`each.key` and `each.value` both hold the set element).
- **Why prefer it for named items:** Each instance has a key-based address in state rather than a fragile numeric index.

### 3. `for` Expressions in Outputs

- Placed `for` expressions inside `output` blocks (`outputs.tf`) to extract specific attributes (`bucket` / `id`) from resource collections:
  - **List output (`[...]`):** `[for b in aws_s3_bucket.list_buckets : b.bucket]`
  - **Map output (`{...}`):** `{ for k, b in aws_s3_bucket.set_buckets : k => b.bucket }`
- For `aws_s3_bucket`, `.id` and `.bucket` both resolve to the full bucket name (`bucket_prefix` + generated suffix).
- `terraform output` reads values from the remote S3 state file, so `terraform apply` must run first to populate or update outputs in state.

### 4. Tagging & State Locking Notes

- Tagged resources with `Environment` and `ManagedBy = "terraform"` to document ownership and avoid manual ClickOps drift.
- Used remote S3 state in `eu-north-1` with native state locking (`use_lockfile = true`), verifying active processes (`ps aux | grep terraform`) before using `terraform force-unlock <LOCK_ID>` on stale locks.
- Remember to run `terraform destroy` after finishing lab verification so test buckets do not remain in AWS.

## Workflow Commands

```bash
terraform validate
terraform plan
terraform apply
terraform output
terraform destroy
```
