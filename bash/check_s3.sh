#!/bin/bash

echo "Starting S3 Security Audit (Full Public Access Block Check)..."
echo "----------------------------------------------------------------"

# Get a list of all S3 bucket names
BUCKETS=$(aws s3api list-buckets --query "Buckets[*].Name" --output text)

# Check if any buckets exist
if [ -z "$BUCKETS" ]; then
    echo "No S3 buckets found (or unable to list buckets)."
    echo "----------------------------------------------------------------"
    exit 0
fi

# Counters for the summary
SAFE_COUNT=0
WARNING_COUNT=0
ERROR_COUNT=0

# Loop through each bucket
for BUCKET in $BUCKETS; do
    # Read all four Public Access Block flags.
    # Output is space-separated in order:
    #   BlockPublicAcls IgnorePublicAcls BlockPublicPolicy RestrictPublicBuckets
    # If no config exists, this call fails -> captured as ERROR.
    if ! CONFIG=$(aws s3api get-public-access-block --bucket "$BUCKET" \
            --query "PublicAccessBlockConfiguration.[BlockPublicAcls,IgnorePublicAcls,BlockPublicPolicy,RestrictPublicBuckets]" \
            --output text 2>/dev/null); then
        echo "[ERROR]   Bucket: $BUCKET — could not read Public Access Block config (permissions or no config set)."
        ERROR_COUNT=$((ERROR_COUNT + 1))
        continue
    fi

    # Split into individual flags
    read -r BLOCK_ACLS IGNORE_ACLS BLOCK_POLICY RESTRICT_PUB <<< "$CONFIG"

    # A bucket is only fully safe if ALL four flags are "True"
    if [ "$BLOCK_ACLS" == "True" ] && [ "$IGNORE_ACLS" == "True" ] \
       && [ "$BLOCK_POLICY" == "True" ] && [ "$RESTRICT_PUB" == "True" ]; then
        echo "[SAFE]    Bucket: $BUCKET — fully blocks public access."
        SAFE_COUNT=$((SAFE_COUNT + 1))
    else
        # Report exactly which flags are missing
        MISSING=""
        [ "$BLOCK_ACLS"     != "True" ] && MISSING+="BlockPublicAcls "
        [ "$IGNORE_ACLS"    != "True" ] && MISSING+="IgnorePublicAcls "
        [ "$BLOCK_POLICY"   != "True" ] && MISSING+="BlockPublicPolicy "
        [ "$RESTRICT_PUB"   != "True" ] && MISSING+="RestrictPublicBuckets "
        echo "[WARNING] Bucket: $BUCKET — missing/false: ${MISSING% }"
        WARNING_COUNT=$((WARNING_COUNT + 1))
    fi
done

echo "----------------------------------------------------------------"
echo "Summary: SAFE=$SAFE_COUNT  WARNING=$WARNING_COUNT  ERROR=$ERROR_COUNT"
echo "Audit Complete."
