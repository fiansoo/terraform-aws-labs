# Day 10: Conditional Expressions, `dynamic` Blocks, and Splat Expressions

Practicing conditional logic, dynamic nested configuration blocks, and splat attribute extraction on AWS (`eu-north-1`) with S3 buckets.

## What Was Covered

### 1. Conditional Expressions (`condition ? true_val : false_val`)

- Used boolean variables (`type = bool`) directly in conditional expressions rather than comparing booleans to numbers or raw strings—for example, `count = var.enable_extra_bucket ? 2 : 1` (ensuring list inputs like `var.buckets_list_names` have enough elements for every index).
- Derived environment-specific bucket prefixes and labels with ternary expressions (`var.environment == "dev" ? "my-bucket-dev-" : "my-bucket-prod-"`), keeping S3 names lowercase with hyphens and no underscores.
- Passed CLI overrides cleanly using `-var="environment=prod"` rather than `-var.environment=...`.

### 2. `dynamic` Blocks (`dynamic` + `for_each` + `content`)

- Defined `local.lifecycle_rules` in `locals.tf` and generated nested `rule` blocks inside `aws_s3_bucket_lifecycle_configuration` using a `dynamic "rule"` block with `for_each` and `content { ... }`.
- Unlike `for_each` on a `resource` (which creates multiple resource instances), a `dynamic` block repeats nested configuration blocks inside a single resource when a provider schema expects blocks rather than map/list attributes.
- When an editor language server (`terraform-ls`) reports a missing declaration for a newly added `locals` block, `terraform validate` and restarting the LSP client (`:LspRestart`) help confirm whether the issue is an actual syntax error or a stale editor index.

### 3. Splat Expressions (`[*]`)

- Extracted attributes across list-based or `count`-indexed resources in `outputs.tf` using `aws_s3_bucket.buckets[*].id` instead of writing a full `for` loop.
- Appended `.id` after `[*]` to pull the bucket IDs rather than returning full resource objects, and kept in mind that `[*]` targets lists/tuples (while `for_each` maps use `for` expressions or `values(...)`).

## Workflow Commands

```bash
terraform validate
terraform plan -var="environment=prod"
terraform apply -var="environment=prod"
terraform output
terraform destroy -var="environment=prod"
```
