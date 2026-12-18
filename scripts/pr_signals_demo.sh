#!/usr/bin/env bash
# Toggle a realistic billing regression to demo PR Signals in Slack.
#   break: apply_coupon treats the coupon as a whole-number percent (10% -> 0.1%),
#          so tests/billing/test_checkout_totals.py fails in fast-test-job.
#   fix:   restore the correct fractional coupon math.
set -euo pipefail

cd "$(dirname "$0")/.."
file=src/billing/discounts.py
good='return amount * (1 - min(1.0, percent))'
bad='return amount * (1 - min(1.0, percent / 100))'

case "${1:-}" in
  break)
    grep -qF "$good" "$file" || { echo "Already broken (or unexpected contents in $file)"; exit 1; }
    FROM="$good" TO="$bad" perl -pi -e 's/\Q$ENV{FROM}\E/$ENV{TO}/' "$file"
    msg="billing: accept whole-number coupon percentages"
    ;;
  fix)
    grep -qF "$bad" "$file" || { echo "Already fixed (or unexpected contents in $file)"; exit 1; }
    FROM="$bad" TO="$good" perl -pi -e 's/\Q$ENV{FROM}\E/$ENV{TO}/' "$file"
    msg="billing: revert coupon percent change"
    ;;
  *)
    echo "usage: $0 {break|fix}" >&2
    exit 2
    ;;
esac

git add "$file"
git commit -m "$msg"
git push
