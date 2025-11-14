# 🔧 Kubernetes Troubleshooting Web UI

<div align="center">

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Docker](https://img.shields.io/badge/docker-ready-brightgreen.svg)
![Kubernetes](https://img.shields.io/badge/kubernetes-1.19%2B-blue.svg)
![Python](https://img.shields.io/badge/python-3.9-blue.svg)

**A powerful web-based troubleshooting tool for Kubernetes that empowers developers to debug issues without DevOps assistance.**

[Features](#-features) • [Quick Start](#-quick-start) • [Deployment](#-deployment-options) • [Configuration](#-configuration) • [Usage](#-usage)

</div>

---

## 📖 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Prerequisites](#-prerequisites)
- [Quick Start](#-quick-start)
- [Deployment Options](#-deployment-options)
  - [Docker Deployment](#1-docker-deployment)
  - [Kubernetes Deployment](#2-kubernetes-deployment)
- [Configuration](#-configuration)
  - [Environment Variables](#environment-variables)
  - [Kubeconfig Setup](#kubeconfig-setup)
  - [Cloud Provider Specific](#cloud-provider-specific-configuration)
- [Usage](#-usage)
- [Architecture](#-architecture)
- [Security Considerations](#-security-considerations)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🎯 Overview

**Kubernetes Troubleshooting Web UI** is a self-service diagnostic tool designed to help developers debug and troubleshoot Kubernetes issues without requiring deep kubectl knowledge or DevOps support. It provides an intuitive web interface for common troubleshooting tasks, smart log analysis, and automated diagnostics.

### Why This Tool?

- **🚀 Developer Self-Service**: Developers can diagnose issues independently
- **⏱️ Faster Resolution**: Quick access to diagnostic information
- **🧠 Smart Analysis**: Automated error pattern detection in logs
- **🔍 Comprehensive Diagnostics**: Pod health, resources, networking, configuration
- **🛠️ Quick Fixes**: One-click actions for common issues
- **📊 Resource Insights**: Real-time resource usage and comparisons

---

## ✨ Features

### 🔍 Diagnostic Capabilities

| Feature | Description |
|---------|-------------|
| **Pod Health Diagnosis** | Complete health check including status, events, restarts, and resource usage |
| **Smart Log Analysis** | Automatic detection of Java, Python, connection, permission, and OOM errors |
| **Resource Analysis** | Cluster and namespace-wide resource monitoring and utilization |
| **Network Diagnostics** | Service connectivity, DNS resolution, and endpoint validation |
| **Configuration Validation** | Verify ConfigMaps, Secrets, environment variables, and volume mounts |
| **Pod Comparison** | Side-by-side comparison of two pods' configurations |

### 🛠️ Quick Fix Actions

- **Restart Pod**: Force pod deletion for automatic restart
- **Force Image Pull**: Recreate deployment pods with fresh image pull
- **Scale Deployment**: Dynamically adjust replica counts
- **Cleanup Failed Pods**: Bulk remove failed and completed pods

### 📋 Basic Operations

- List pods, services, deployments
- View current and previous container logs
- Describe pod details
- View recent namespace events

---

## 📋 Prerequisites

### Required

- **Docker** (20.10+) or **Kubernetes** (1.19+)
- **kubectl** (1.19+) - included in Docker image
- Valid **kubeconfig** file with appropriate permissions

### Optional (Cloud-Specific)

- **AWS CLI** - For EKS clusters (included in Docker image)
- **AWS Credentials** - For EKS authentication

### Kubernetes Permissions Required

The service account needs the following permissions:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: kubectl-webui-role
rules:
- apiGroups: [""]
  resources: ["pods", "pods/log", "services", "events", "configmaps", "secrets", "namespaces", "nodes"]
  verbs: ["get", "list", "watch", "delete"]
- apiGroups: ["apps"]
  resources: ["deployments", "replicasets", "statefulsets"]
  verbs: ["get", "list", "watch", "patch", "update"]
- apiGroups: [""]
  resources: ["pods/exec"]
  verbs: ["create"]
- apiGroups: ["metrics.k8s.io"]
  resources: ["pods", "nodes"]
  verbs: ["get", "list"]
```

---

## 🚀 Quick Start

### Test Locally with Docker

```bash
# Clone the repository
git clone https://github.com/yourusername/kubectl-webui.git
cd kubectl-webui

# Build the image
docker build -t kubectl-webui:latest .

# Run with your local kubeconfig (On-Prem/Minikube/Kind)
docker run -d \
  -p 8080:8080 \
  -v ~/.kube/config:/home/app/.kube/config:ro \
  --name kubectl-webui \
  kubectl-webui:latest

# Access the UI
open http://localhost:8080
```

---

## 📦 Deployment Options

### 1. Docker Deployment

#### A. On-Premise Kubernetes / Minikube / Kind

**Using local kubeconfig:**

```bash
docker run -d \
  --name kubectl-webui \
  -p 8080:8080 \
  -v ~/.kube/config:/home/app/.kube/config:ro \
  kubectl-webui:latest
```

**Using custom kubeconfig location:**

```bash
docker run -d \
  --name kubectl-webui \
  -p 8080:8080 \
  -v /path/to/your/kubeconfig:/home/app/.kube/config:ro \
  -e KUBECONFIG=/home/app/.kube/config \
  kubectl-webui:latest
```

#### B. AWS EKS

**Option 1: Using AWS credentials (Recommended for EKS):**

```bash
docker run -d \
  --name kubectl-webui \
  -p 8080:8080 \
  -v ~/.kube/config:/home/app/.kube/config:ro \
  -e AWS_REGION=us-east-1 \
  -e AWS_ACCESS_KEY_ID=your_access_key \
  -e AWS_SECRET_ACCESS_KEY=your_secret_key \
  kubectl-webui:latest
```

**Option 2: Using IAM Role (EC2/ECS):**

```bash
docker run -d \
  --name kubectl-webui \
  -p 8080:8080 \
  -v ~/.kube/config:/home/app/.kube/config:ro \
  -e AWS_REGION=us-east-1 \
  kubectl-webui:latest
```

#### C. GKE (Google Kubernetes Engine)

```bash
docker run -d \
  --name kubectl-webui \
  -p 8080:8080 \
  -v ~/.kube/config:/home/app/.kube/config:ro \
  -v ~/.config/gcloud:/home/app/.config/gcloud:ro \
  kubectl-webui:latest
```

#### D. AKS (Azure Kubernetes Service)

```bash
docker run -d \
  --name kubectl-webui \
  -p 8080:8080 \
  -v ~/.kube/config:/home/app/.kube/config:ro \
  -v ~/.azure:/home/app/.azure:ro \
  kubectl-webui:latest
```

---

### 2. Kubernetes Deployment

#### Step 1: Create Namespace (Optional)

```bash
kubectl create namespace kubectl-webui
```

#### Step 2: Create Kubeconfig Secret

**For On-Premise/Minikube:**

```bash
kubectl create secret generic kubectl-webui-kubeconfig \
  --from-file=config=$HOME/.kube/config \
  -n kubectl-webui
```

**For EKS:**

```bash
# First, create kubeconfig for EKS
aws eks update-kubeconfig --name your-cluster-name --region us-east-1

# Then create secret
kubectl create secret generic kubectl-webui-kubeconfig \
  --from-file=config=$HOME/.kube/config \
  -n kubectl-webui
```

#### Step 3: Create AWS Credentials Secret (EKS Only)

```bash
kubectl create secret generic kubectl-webui-aws-credentials \
  --from-literal=AWS_REGION=us-east-1 \
  --from-literal=AWS_ACCESS_KEY_ID=your_access_key \
  --from-literal=AWS_SECRET_ACCESS_KEY=your_secret_key \
  -n kubectl-webui
```

**For On-Premise clusters, create an empty secret:**

```bash
kubectl create secret generic kubectl-webui-aws-credentials \
  --from-literal=DUMMY=value \
  -n kubectl-webui
```

#### Step 4: Create RBAC Resources

```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: ServiceAccount
metadata:
  name: kubectl-webui
  namespace: kubectl-webui
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: kubectl-webui-role
rules:
- apiGroups: [""]
  resources: ["pods", "pods/log", "services", "events", "configmaps", "secrets", "namespaces", "nodes", "endpoints"]
  verbs: ["get", "list", "watch", "delete"]
- apiGroups: ["apps"]
  resources: ["deployments", "replicasets", "statefulsets"]
  verbs: ["get", "list", "watch", "patch", "update"]
- apiGroups: [""]
  resources: ["pods/exec"]
  verbs: ["create"]
- apiGroups: ["metrics.k8s.io"]
  resources: ["pods", "nodes"]
  verbs: ["get", "list"]
- apiGroups: ["networking.k8s.io"]
  resources: ["networkpolicies"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: kubectl-webui-binding
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: kubectl-webui-role
subjects:
- kind: ServiceAccount
  name: kubectl-webui
  namespace: kubectl-webui
EOF
```

#### Step 5: Deploy Application

```bash
kubectl apply -f k8s-files/
```

#### Step 6: Access the Application

**Option A: Port Forward (Development):**

```bash
kubectl port-forward -n kubectl-webui service/kubectl-webui 8080:80
```

Then access: http://localhost:8080

**Option B: LoadBalancer (Cloud):**

```bash
# Change service type to LoadBalancer
kubectl patch service kubectl-webui -n kubectl-webui -p '{"spec":{"type":"LoadBalancer"}}'

# Get external IP
kubectl get service kubectl-webui -n kubectl-webui
```

**Option C: Ingress (Production):**

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: kubectl-webui-ingress
  namespace: kubectl-webui
  annotations:
    kubernetes.io/ingress.class: nginx
    cert-manager.io/cluster-issuer: letsencrypt-prod
spec:
  tls:
  - hosts:
    - kubectl-webui.yourdomain.com
    secretName: kubectl-webui-tls
  rules:
  - host: kubectl-webui.yourdomain.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: kubectl-webui
            port:
              number: 80
```

---

## ⚙️ Configuration

### Environment Variables

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| `KUBECONFIG` | No | `/home/app/.kube/config` | Path to kubeconfig file |
| `AWS_REGION` | EKS Only | - | AWS region for EKS cluster |
| `AWS_ACCESS_KEY_ID` | EKS Only | - | AWS access key for authentication |
| `AWS_SECRET_ACCESS_KEY` | EKS Only | - | AWS secret key for authentication |

### Kubeconfig Setup

#### Generate Kubeconfig for Different Clusters

**Minikube:**
```bash
kubectl config view --flatten --minify > kubeconfig-minikube.yaml
```

**EKS:**
```bash
aws eks update-kubeconfig --name cluster-name --region us-east-1 --kubeconfig kubeconfig-eks.yaml
```

**GKE:**
```bash
gcloud container clusters get-credentials cluster-name --region us-central1 --project project-id
kubectl config view --flatten --minify > kubeconfig-gke.yaml
```

**AKS:**
```bash
az aks get-credentials --resource-group myResourceGroup --name myAKSCluster --file kubeconfig-aks.yaml
```

### Cloud Provider Specific Configuration

#### AWS EKS

**Required IAM Permissions:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "eks:DescribeCluster",
        "eks:ListClusters"
      ],
      "Resource": "*"
    }
  ]
}
```

**Kubeconfig for EKS:**
```yaml
apiVersion: v1
kind: Config
clusters:
- cluster:
    server: https://YOUR-EKS-ENDPOINT.eks.amazonaws.com
    certificate-authority-data: YOUR-CA-DATA
  name: eks-cluster
contexts:
- context:
    cluster: eks-cluster
    user: eks-user
  name: eks-context
current-context: eks-context
users:
- name: eks-user
  user:
    exec:
      apiVersion: client.authentication.k8s.io/v1beta1
      command: aws
      args:
        - eks
        - get-token
        - --cluster-name
        - your-cluster-name
        - --region
        - us-east-1
```

#### On-Premise / Self-Hosted

No additional configuration needed. Just ensure:
1. Valid kubeconfig with cluster access
2. Network connectivity to API server
3. Valid certificates (if using TLS)

**Example kubeconfig:**
```yaml
apiVersion: v1
kind: Config
clusters:
- cluster:
    server: https://kubernetes.example.com:6443
    certificate-authority-data: YOUR-CA-DATA
  name: production
contexts:
- context:
    cluster: production
    user: kubectl-webui
  name: production-context
current-context: production-context
users:
- name: kubectl-webui
  user:
    token: YOUR-SERVICE-ACCOUNT-TOKEN
```

---

## 📖 Usage

### 1. Select an Action

Click on any action button from the sidebar:
- **Diagnostics**: Diagnose pod, analyze logs, check resources
- **Quick Fixes**: Restart pods, scale deployments
- **Basic Operations**: List resources, view logs

### 2. Fill Required Parameters

- **Namespace**: Target Kubernetes namespace (default: `default`)
- **Pod Name**: Name of the pod (required for most actions)
- **Container Name**: Specific container (optional, for multi-container pods)
- **Additional Parameters**: Action-specific parameters

### 3. Execute Command

Click "Execute" and view results in real-time.

### Example Use Cases

#### Scenario 1: Pod is CrashLooping

1. Click **"Diagnose Pod"**
2. Enter namespace and pod name
3. Review diagnostics output for:
   - Restart count
   - Exit codes
   - Recent events
   - Resource limits
4. Use **"Analyze Logs"** to find specific errors
5. If needed, use **"Get Previous Logs"** to see crashed container logs

#### Scenario 2: High Memory Usage

1. Click **"Check Resources"**
2. Review namespace resource usage
3. Click **"Diagnose Pod"** on high-usage pods
4. Compare resource requests vs actual usage
5. Use **"Scale Deployment"** if needed

#### Scenario 3: Network Issues

1. Click **"Network Check"**
2. Enter service or pod name
3. Review:
   - Service endpoints
   - Pod IP addresses
   - DNS resolution
   - Network policies

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        User Browser                         │
└─────────────────┬───────────────────────────────────────────┘
                  │ HTTP/HTTPS
                  ▼
┌─────────────────────────────────────────────────────────────┐
│                    Nginx (Port 8080)                        │
│                  (Reverse Proxy)                            │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│              Flask Application (Port 5000)                  │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │            REST API Endpoints                        │  │
│  │  - /execute  - /health  - /debug                     │  │
│  └────────────────────┬─────────────────────────────────┘  │
│                       │                                     │
│                       ▼                                     │
│  ┌──────────────────────────────────────────────────────┐  │
│  │        Shell Script Executor                         │  │
│  │     (kubectl-commands.sh)                            │  │
│  └────────────────────┬─────────────────────────────────┘  │
└────────────────────────┼─────────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────┐
│                  kubectl CLI                                │
│                  (uses kubeconfig)                          │
└────────────────────────┬────────────────────────────────────┘
                        │
                        ▼
┌─────────────────────────────────────────────────────────────┐
│              Kubernetes API Server                          │
│                                                             │
│    ┌──────────┐  ┌──────────┐  ┌──────────┐              │
│    │   Pods   │  │ Services │  │Deployments│              │
│    └──────────┘  └──────────┘  └──────────┘              │
└─────────────────────────────────────────────────────────────┘
```

### Components

- **Nginx**: Reverse proxy and static file serving
- **Flask**: Python web framework handling API requests
- **Shell Scripts**: Execute kubectl commands
- **Supervisor**: Process manager for nginx and flask

---

## 🔒 Security Considerations

### Best Practices

1. **RBAC Permissions**: Grant minimal required permissions
2. **Network Policies**: Restrict pod-to-pod communication
3. **TLS/SSL**: Use HTTPS in production with valid certificates
4. **Authentication**: Implement authentication layer (OAuth, LDAP, etc.)
5. **Audit Logging**: Enable Kubernetes audit logs
6. **Secret Management**: Use Kubernetes secrets or external secret managers
7. **Image Scanning**: Scan Docker images for vulnerabilities

### Production Hardening

```yaml
# Add authentication via OAuth2 Proxy
apiVersion: apps/v1
kind: Deployment
metadata:
  name: oauth2-proxy
spec:
  template:
    spec:
      containers:
      - name: oauth2-proxy
        image: quay.io/oauth2-proxy/oauth2-proxy:latest
        args:
        - --provider=google
        - --email-domain=yourdomain.com
        - --upstream=http://kubectl-webui:80
        - --http-address=0.0.0.0:4180
```

### Recommended Security Headers

Add to nginx configuration:
```nginx
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header Strict-Transport-Security "max-age=31536000" always;
```

---

## 🔧 Troubleshooting

### Common Issues

#### 1. "Unable to connect to cluster"

**Cause**: Invalid kubeconfig or network issues

**Solution**:
```bash
# Test kubeconfig
kubectl --kubeconfig=/path/to/config get nodes

# Check if kubeconfig is mounted correctly
docker exec kubectl-webui cat /home/app/.kube/config
```

#### 2. "Error: Unauthorized"

**Cause**: Insufficient RBAC permissions

**Solution**:
```bash
# Check service account permissions
kubectl auth can-i get pods --as=system:serviceaccount:kubectl-webui:kubectl-webui

# Verify ClusterRoleBinding
kubectl get clusterrolebinding kubectl-webui-binding -o yaml
```

#### 3. EKS: "aws-iam-authenticator not found"

**Cause**: AWS CLI not properly configured

**Solution**:
```bash
# Ensure AWS credentials are set
docker exec kubectl-webui aws sts get-caller-identity

# Update kubeconfig with proper AWS CLI path
kubectl exec -it <pod-name> -- aws eks update-kubeconfig --name cluster-name
```

#### 4. "Metrics not available"

**Cause**: Metrics server not installed

**Solution**:
```bash
# Install metrics-server
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

#### 5. "Permission denied" on files

**Cause**: File permission issues

**Solution**:
```bash
# Fix kubeconfig permissions
chmod 600 ~/.kube/config

# In container, check ownership
docker exec kubectl-webui ls -la /home/app/.kube/
```

### Debug Mode

Access debug endpoint to verify configuration:
```bash
curl http://localhost:8080/debug
```

Example output:
```json
{
  "user": "app",
  "uid": 1000,
  "kubeconfig": "/home/app/.kube/config",
  "kubeconfig_exists": true,
  "aws_region": "us-east-1",
  "aws_access_key_present": true
}
```

### Enable Verbose Logging

```bash
# Run with debug logs
docker run -d \
  -e FLASK_ENV=development \
  -e FLASK_DEBUG=1 \
  kubectl-webui:latest
```

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Setup

```bash
# Clone repository
git clone https://github.com/yourusername/kubectl-webui.git
cd kubectl-webui

# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Run Flask in development mode
export FLASK_APP=app.py
export FLASK_ENV=development
flask run
```

### Contribution Guidelines

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow PEP 8 for Python code
- Use meaningful variable and function names
- Add comments for complex logic
- Update documentation for new features

---

## 📝 Changelog

### Version 2.0.0 (Current)
- ✨ Complete rewrite with troubleshooting focus
- 🔍 Added smart log analysis
- 📊 Resource usage monitoring
- 🌐 Network diagnostics
- ⚙️ Configuration validation
- 🔄 Pod comparison tool
- 🛠️ Quick fix actions

### Version 1.0.0
- 🎉 Initial release
- Basic kubectl commands
- Simple web UI

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2024 Your Name

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 🙏 Acknowledgments

- Kubernetes community for excellent documentation
- Flask and Python communities
- All contributors and users of this tool

---

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/kubectl-webui/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/kubectl-webui/discussions)
- **Documentation**: [Wiki](https://github.com/yourusername/kubectl-webui/wiki)

---

## 🗺️ Roadmap

- [ ] Multi-cluster support
- [ ] Real-time pod logs streaming
- [ ] Custom dashboard widgets
- [ ] Alert integration (Slack, Teams, PagerDuty)
- [ ] Saved troubleshooting workflows
- [ ] Historical metrics and trends
- [ ] Export diagnostic reports
- [ ] Multi-user authentication
- [ ] Role-based access control
- [ ] Dark mode UI

---

<div align="center">

**⭐ If you find this project useful, please consider giving it a star on GitHub! ⭐**

Made with ❤️ by the DevOps Community

</div>

---

## Additional Files to Create

### 1. `.gitignore`

```gitignore
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
env/
ENV/
*.egg-info/
dist/
build/

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Logs
*.log
logs/

# Secrets
*.pem
*.key
kubeconfig*
.env
*.secret

# Docker
.dockerignore

# Testing
.pytest_cache/
.coverage
htmlcov/
```

### 2. `LICENSE`

```
MIT License

Copyright (c) 2024 [Your Name]

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### 3. `CONTRIBUTING.md`

```markdown
# Contributing to Kubernetes Troubleshooting Web UI

First off, thank you for considering contributing! 🎉

## Code of Conduct

This project adheres to a code of conduct. By participating, you are expected to uphold this code.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check existing issues. When creating a bug report, include:

- **Clear title and description**
- **Steps to reproduce**
- **Expected vs actual behavior**
- **Environment details** (OS, Kubernetes version, deployment method)
- **Logs and error messages**

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. Provide:

- **Clear use case**
- **Expected behavior**
- **Mockups** (if UI related)

### Pull Requests

1. Fork the repo
2. Create a branch (`git checkout -b feature/your-feature`)
3. Make your changes
4. Test thoroughly
5. Commit with clear messages
6. Push and create a PR

### Development Workflow

```bash
# Setup
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Run tests (if available)
pytest

# Run locally
flask run
```

## Style Guide

- Python: Follow PEP 8
- JavaScript: Use ES6+
- Shell: Follow Google Shell Style Guide
- Comments: Write clear, concise comments

## Testing

- Test all new features
- Ensure existing tests pass
- Add tests for bug fixes

Thank you! 🙌
```

### 4. `SECURITY.md`

```markdown
# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 2.0.x   | :white_check_mark: |
| 1.0.x   | :x:                |

## Reporting a Vulnerability

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them via email to: [security@yourdomain.com]

Include:
- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

You should receive a response within 48 hours.

## Security Best Practices

When deploying this application:

1. Always use HTTPS in production
2. Implement authentication/authorization
3. Use RBAC with minimal permissions
4. Regularly update dependencies
5. Scan Docker images for vulnerabilities
6. Enable audit logging
7. Use network policies
8. Rotate credentials regularly

## Known Security Considerations

- This tool provides cluster access via web interface
- Implement additional authentication in production
- Restrict network access using ingress rules
- Monitor and audit all actions performed

Thank you for helping keep this project secure!
```

Now your GitHub repository is ready with comprehensive documentation! 🚀
