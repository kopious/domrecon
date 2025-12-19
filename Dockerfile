# Production-ready Dockerfile for domrecon (AWS Batch optimized)
FROM public.ecr.aws/amazonlinux/amazonlinux:2 AS builder

# Install OS deps
RUN yum update -y && \
    yum install -y tar gzip curl python3 python3-pip git && \
    yum clean all

# Install Go (matching install-deps.sh)
RUN curl -L https://dl.google.com/go/go1.20.linux-amd64.tar.gz -o go-install.tar.gz && \
    tar -C /usr/local -xzf go-install.tar.gz && \
    rm go-install.tar.gz
ENV PATH="/usr/local/go/bin:${PATH}"

# Add non-root user for security
RUN useradd -m appuser

# Copy scripts and install Go tools
WORKDIR /app
COPY . .
RUN chmod +x install-deps.sh domrecon.sh && ./install-deps.sh

# Install Python deps for S3 upload
RUN pip3 install --no-cache-dir -r requirements.txt

# Set up runtime dirs
RUN mkdir -p /data && chown appuser:appuser /data

USER appuser
WORKDIR /app

# Default entrypoint (can be overridden by AWS Batch CMD)
ENTRYPOINT ["./domrecon.sh"]
CMD ["example.com"]
