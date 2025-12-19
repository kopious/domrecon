# domrecon: AWS Batch + Docker + S3

This project is containerized and ready for scalable, secure batch processing on AWS Batch, with outputs to S3.

---

## 1. Build & Push Docker Image to ECR

1. Authenticate Docker to ECR:
   ```sh
   aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin <account>.dkr.ecr.<region>.amazonaws.com
   ```
2. Build the image:
   ```sh
   docker build -t domrecon:latest .
   ```
3. Tag and push:
   ```sh
   docker tag domrecon:latest <account>.dkr.ecr.<region>.amazonaws.com/domrecon:latest
   docker push <account>.dkr.ecr.<region>.amazonaws.com/domrecon:latest
   ```

---

## 2. Deploy Infrastructure with AWS CDK

1. Install dependencies:
   ```sh
   cd cdk
   npm install
   ```
2. Bootstrap and deploy:
   ```sh
   cdk bootstrap
   cdk deploy
   ```
   - Outputs will include S3 bucket name, Batch Job Definition ARN, and Job Queue ARN.

---

## 3. Submit a Job to AWS Batch

- Use the AWS Console or CLI:
  ```sh
  aws batch submit-job \
    --job-name domrecon-job \
    --job-queue <JobQueueArn> \
    --job-definition <JobDefinitionArn> \
    --container-overrides 'command=["domrecon.sh","example.com"],environment=[{name=S3_BUCKET,value=<bucket>}]'
  ```
  - Replace `<JobQueueArn>`, `<JobDefinitionArn>`, and `<bucket>` with your values from the CDK output.

---

## 4. Output to S3

- The container runs your main job script (default: `analyze.sh`).
- After job completion, call the included helper to upload results:
  ```sh
  python3 upload_to_s3.py <local_file> <bucket> <key>
  ```
- The Batch job role is granted permission to write to the S3 bucket via IAM role (no hardcoded keys required).

---

## 5. Logging & Monitoring

- All job logs are sent to Amazon CloudWatch Logs (log group created by CDK).
- Retry strategy and timeouts are set in the Batch Job Definition.

---

## 6. Test Locally with Docker

1. Build the image:
   ```sh
   docker build -t domrecon:latest .
   ```
2. Run a test job (output to /tmp):
   ```sh
   docker run --rm -v /tmp:/data domrecon:latest example.com
   ```
3. (Optional) Test S3 upload (requires AWS credentials):
   ```sh
   docker run --rm -e AWS_REGION=<region> -e AWS_PROFILE=default domrecon:latest bash -c 'python3 upload_to_s3.py /data/whatweb.txt <bucket> whatweb.txt'
   ```

---

## 7. Customization

- Change the entrypoint or command in the Dockerfile or via AWS Batch job submission.
- Pass runtime parameters as command-line arguments or environment variables.

---

## 8. Security

- Uses IAM roles for S3 access (no credentials in image).
- Non-root user in the container.

---

## 9. Infrastructure as Code

- See `cdk/` for AWS CDK project (TypeScript).
- Provisions S3, IAM, Batch compute, job queue, job definition, logging.

---

## 10. Cleanup

- To remove all provisioned resources:
  ```sh
  cd cdk
  cdk destroy
  ```

---

For any issues, see the comments in the relevant files or open an issue.
