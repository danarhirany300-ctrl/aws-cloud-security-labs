import boto3
from botocore.exceptions import ClientError

# Connect to the AWS S3 service in your home region
s3_client = boto3.client('s3', region_name='us-east-2')

print("Starting Python S3 Security Audit...")
print("------------------------------------")

# Get the list of all buckets
try:
    response = s3_client.list_buckets()
except ClientError as e:
    print(f"[ERROR] Could not list buckets: {e}")
    raise SystemExit(1)

BUCKETS = response.get('Buckets', [])

if not BUCKETS:
    print("No S3 buckets found.")
    print("------------------------------------")
    raise SystemExit(0)

# Counters
safe_count = 0
warning_count = 0
error_count = 0

# Loop through each bucket
for bucket in BUCKETS:
    bucket_name = bucket['Name']

    try:
        # Read the public access block configuration
        config = s3_client.get_public_access_block(Bucket=bucket_name)['PublicAccessBlockConfiguration']

        # A bucket is only fully safe if ALL 4 flags are True
        all_locked = all([
            config.get('BlockPublicAcls', False),
            config.get('IgnorePublicAcls', False),
            config.get('BlockPublicPolicy', False),
            config.get('RestrictPublicBuckets', False),
        ])

        if all_locked:
            print(f"[SAFE]    {bucket_name} — all 4 locks are on.")
            safe_count += 1
        else:
            missing = [
                name for name, key in [
                    ("BlockPublicAcls",     "BlockPublicAcls"),
                    ("IgnorePublicAcls",    "IgnorePublicAcls"),
                    ("BlockPublicPolicy",   "BlockPublicPolicy"),
                    ("RestrictPublicBuckets","RestrictPublicBuckets"),
                ]
                if not config.get(key, False)
            ]
            print(f"[WARNING] {bucket_name} — locks off: {', '.join(missing)}")
            print(f"          Fixing it now...")
            _fix_bucket(bucket_name)
            print(f"[FIXED]   {bucket_name} is now fully locked.")
            warning_count += 1

    except s3_client.exceptions.NoSuchPublicAccessBlockConfiguration:
        # No config exists at all — this bucket is genuinely unprotected
        print(f"[WARNING] {bucket_name} — has NO public access block configured.")
        print(f"          Fixing it now...")
        _fix_bucket(bucket_name)
        print(f"[FIXED]   {bucket_name} is now fully locked.")
        warning_count += 1

    except ClientError as e:
        # Any OTHER error (permission denied, bucket deleted, throttling, etc.)
        code = e.response.get('Error', {}).get('Code', 'Unknown')
        print(f"[ERROR]   {bucket_name} — could not check: {code}")
        error_count += 1


def _fix_bucket(bucket_name):
    """Apply all 4 public access block flags to a bucket."""
    s3_client.put_public_access_block(
        Bucket=bucket_name,
        PublicAccessBlockConfiguration={
            'BlockPublicAcls': True,
            'IgnorePublicAcls': True,
            'BlockPublicPolicy': True,
            'RestrictPublicBuckets': True,
        }
    )


print("------------------------------------")
print(f"Summary: SAFE={safe_count}  WARNING={warning_count}  ERROR={error_count}")
print("Audit Complete.")
