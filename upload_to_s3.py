import sys
import boto3
import os

def upload_file(file_path, bucket, key):
    s3 = boto3.client('s3')
    s3.upload_file(file_path, bucket, key)
    print(f"Uploaded {file_path} to s3://{bucket}/{key}")

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Usage: upload_to_s3.py <file_path> <bucket> <key>")
        sys.exit(1)
    upload_file(sys.argv[1], sys.argv[2], sys.argv[3])
