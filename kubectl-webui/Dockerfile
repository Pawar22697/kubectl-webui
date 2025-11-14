FROM python:3.9-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    ca-certificates \
    gnupg \
    lsb-release \
    nginx \
    supervisor \
    dos2unix \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Install kubectl
RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" && \
    chmod +x kubectl && \
    mv kubectl /usr/local/bin/

# Install AWS CLI (for EKS support)
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf aws awscliv2.zip

# Create app user
RUN useradd -m -u 1000 app && \
    mkdir -p /home/app/.kube && \
    chown -R app:app /home/app

# Set working directory
WORKDIR /app

# Copy requirements and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY app.py .
COPY templates/ templates/
COPY static/ static/
COPY scripts/ scripts/
COPY nginx.conf /etc/nginx/nginx.conf
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Fix line endings and set permissions for scripts
RUN dos2unix /app/scripts/*.sh && \
    chmod +x /app/scripts/*.sh && \
    chown -R app:app /app

# Create all necessary directories and set permissions
RUN mkdir -p /var/log/nginx /var/lib/nginx /run /var/log/flask /var/log/supervisor && \
    chown -R app:app /var/log/nginx /var/lib/nginx /run /var/log/flask /var/log/supervisor

# Expose port
EXPOSE 8080

# Run as app user
USER app

# Start supervisor
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
