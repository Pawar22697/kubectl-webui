# 🔧 Kubernetes Troubleshooting Web UI

## Development Notes
This tool was architected and developed by Shubham Pawar with assistance from AI tools for rapid prototyping and code generation.

<div align="center">

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Docker](https://img.shields.io/badge/docker-ready-brightgreen.svg)
![Kubernetes](https://img.shields.io/badge/kubernetes-1.19%2B-blue.svg)
![Python](https://img.shields.io/badge/python-3.9-blue.svg)

A powerful web-based troubleshooting tool for Kubernetes that empowers developers to debug issues.

[Features](#-features) • [Quick Start](#-quick-start) • [Deployment](#-deployment) • [Documentation](#-documentation)

</div>

---

## 📖 Overview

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

- **Pod Health Diagnosis**: Complete health check including status, events, restarts, and resource usage
- **Smart Log Analysis**: Automatic detection of Java, Python, connection, permission, and OOM errors
- **Resource Analysis**: Cluster and namespace-wide resource monitoring and utilization
- **Network Diagnostics**: Service connectivity, DNS resolution, and endpoint validation
- **Configuration Validation**: Verify ConfigMaps, Secrets, environment variables, and volume mounts
- **Pod Comparison**: Side-by-side comparison of two pods' configurations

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

- **Docker** (27.00+) or **Kubernetes** (1.28+)
- **kubectl** (1.30+) - included in Docker image
- Valid **kubeconfig** file with appropriate permissions

### Optional (Cloud-Specific)

- **AWS Credentials** - For EKS clusters
- **GCP Credentials** - For GKE clusters
- **Azure Credentials** - For AKS clusters

---

## 🚀 Quick Start

### 1. Clone Repository

git clone https://github.com/Pawar22697/kubectl-webui.git
cd kubectl-webui
