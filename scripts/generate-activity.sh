#!/usr/bin/env bash
set -euo pipefail

# Read invoices every five seconds and create one every thirty until stopped.
url="$(terraform -chdir=02-application-service output -raw application_url)"
cookie="user_email=workshop-activity@example.invalid"

i=0
while :; do
  curl -fsSL --cookie "$cookie" "$url/past-invoices" >/dev/null

  if ((i % 6 == 0)); then
    curl -fsSL \
      --cookie "$cookie" \
      --data-urlencode "companyName=Workshop Supply" \
      --data-urlencode "companyDetails=Synthetic workshop data" \
      --data-urlencode "customerName=Demo Customer $((i / 6 + 1))" \
      --data-urlencode "customerDetails=Synthetic workshop data" \
      --data-urlencode "expenses[0][description]=Workshop activity $((i / 6 + 1))" \
      --data-urlencode "expenses[0][cost]=10.00" \
      --data-urlencode "taxRate=13" \
      "$url/generate" >/dev/null

    echo "Created invoice $((i / 6 + 1))"
  fi

  ((i += 1))
  sleep 5
done
