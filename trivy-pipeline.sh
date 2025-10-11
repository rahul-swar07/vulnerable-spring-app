#!/bin/bash

# Step 1: Run Trivy scan
trivy fs . --format json -o trivy-report.json

# Step 2: Parse report and process vulnerabilities
jq -c '.Results[] | select(.Vulnerabilities != null and (.Vulnerabilities | length > 0))' trivy-report.json | while read result; do
  for sev in CRITICAL HIGH MEDIUM LOW; do
    vul_obj=$(echo "$result" | jq -c --arg sev "$sev" '.Vulnerabilities[] | select(.Severity == $sev)')
    if [ -n "$vul_obj" ]; then
      PkgName=$(echo "$vul_obj" | jq -r '.PkgName')
      InstalledVersion=$(echo "$vul_obj" | jq -r '.InstalledVersion')
      # Find all FixedVersion(s) higher than InstalledVersion
      FixedVersions=$(echo "$vul_obj" | jq -r '.FixedVersion // ""' | tr ',' '\n' | grep -v '^$' | awk -v iv="$InstalledVersion" '{if($1 > iv) print $1}' | tr '\n' ',' | sed 's/,$//')
      # Call pipeline.sh with parameters
      ./pipeline.sh "$PkgName" "$InstalledVersion" "$FixedVersions"
      break
    fi
  done
done