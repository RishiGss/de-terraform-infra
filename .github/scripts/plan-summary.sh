#!/usr/bin/env bash
# Prints a short list of what a saved Terraform plan would change.
# Use:  bash plan-summary.sh <folder> <plan file in that folder>
#
# It shows only the kind of change and the name of the resource, never the values.
# The repo is public, and the full plan can contain things that shouldn't be.
set -euo pipefail

# "terraform show -json" turns the plan into JSON, and jq picks out what we need:
# no-op = nothing to do, read = only looks something up. Both are left out
terraform -chdir="$1" show -json "$2" | jq -r '
  [ .resource_changes[]?
    | select(.change.actions != ["no-op"] and .change.actions != ["read"])
    | { address,
        kind: ( if   .change.actions == ["create"] then "create"
                elif .change.actions == ["update"] then "change"
                elif .change.actions == ["delete"] then "DELETE"
                elif (.change.actions | contains(["create", "delete"])) then "REPLACE (delete and create again)"
                else (.change.actions | join(", ")) end ) } ]
  | if length == 0 then "No changes."
    else "\(length) change(s):", "", (.[] | "- **\(.kind)** `\(.address)`") end'