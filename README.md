# AWS EKS Deployment Platform
### Cloud Engineering | DevOps | Infrastructure as Code | CI/CD | GitOps

A hands-on cloud engineering project demonstrating how to containerize an application, provision AWS infrastructure, deploy workloads to Kubernetes, automate delivery, and scale application and infrastructure capacity.

**Author:** Aaron Mercado  
**GitHub:** [MercadoCloud](https://github.com/MercadoCloud)  
**Repository:** [Tech Challenge 2 - EKS Deployment](https://github.com/MercadoCloud/tech-challenge-2-eks-deployment)  
**AWS Region:** `us-east-2`

---

## Project Overview

This project deploys a Python Flask application to Amazon Elastic Kubernetes Service (EKS).

It combines infrastructure provisioning, Docker containerization, Kubernetes orchestration, automated CI/CD, and GitOps into one deployment platform.

Two deployment workflows are implemented:

1. **Jenkins CI/CD:** Builds the Docker image, publishes it to Amazon ECR, and deploys the application to EKS using Helm.
2. **GitOps:** GitHub Actions builds and publishes new images, updates the Helm configuration in Git, and Argo CD synchronizes the desired application state with EKS.

The project also implements Kubernetes Horizontal Pod Autoscaling and AWS Cluster Autoscaler.

## Architecture

```text
Developer
   |
   v
GitHub Repository
   |
   +----------------------+----------------------+
   |                                             |
   v                                             v
Jenkins Pipeline                          GitHub Actions
   |                                             |
   v                                             v
Amazon ECR                                  Amazon ECR
   |                                             |
   v                                             v
Helm Deployment                         Updated Helm Values
   |                                             |
   |                                             v
   |                                         Argo CD
   |                                             |
   +----------------------+----------------------+
                          |
                          v
                    Amazon EKS
                          |
              +-----------+-----------+
              |                       |
              v                       v
        Flask Application       Kubernetes HPA
              |                       |
              v                       v
        Kubernetes Service      Pod Scaling
              |
              v
       AWS Load Balancer
              |
              v
         Public Users

       Cluster Autoscaler
              |
              v
       AWS Auto Scaling Group
              |
              v
         EKS Worker Nodes
```

## Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Amazon EKS | Managed Kubernetes |
| Amazon ECR | Container image registry |
| EC2 | Kubernetes worker nodes |
| IAM and OIDC | Identity and access management |
| Terraform | Infrastructure as Code |
| Docker | Containerization |
| Python and Flask | Application |
| Gunicorn | Application server |
| Kubernetes | Workload orchestration |
| Helm | Kubernetes packaging and deployment |
| Jenkins | CI/CD |
| GitHub Actions | Automated image build and publishing |
| Argo CD | GitOps continuous delivery |
| HPA | Application pod autoscaling |
| Cluster Autoscaler | Worker node autoscaling |

## Application

The application is a Python Flask web service.

It provides:

- A homepage displaying a Hello World message.
- A `/health` endpoint returning application health status.
- A Gunicorn application server running inside Docker.

| Endpoint | Purpose |
|---|---|
| `/` | Application homepage |
| `/health` | Health check |

### Live Deployment

- **Application:** [Open the deployed application](http://k8s-default-techchal-c8df0ee7ce-750947291.us-east-2.elb.amazonaws.com/)
- **Health check:** [Verify application health](http://k8s-default-techchal-c8df0ee7ce-750947291.us-east-2.elb.amazonaws.com/health)

## Docker Containerization

The Dockerfile is located at `docker/Dockerfile`.

The container uses Python 3.12 slim and Gunicorn to serve the Flask application.

Build the image:

```bash
docker build -f docker/Dockerfile -t tech-challenge-2-app:v1 .
```

Run the container:

```bash
docker run -d --name tech-challenge-2-container -p 5000:5000 tech-challenge-2-app:v1
```

Test the health endpoint:

```bash
curl http://localhost:5000/health
```

Expected response:

```json
{"status":"healthy"}
```

## Infrastructure as Code

Terraform configuration is maintained in the `terraform/` directory.

Terraform provisions the AWS infrastructure required for the EKS environment.

Typical workflow:

```bash
cd terraform
terraform init
terraform validate
terraform plan
terraform apply
```

Review the execution plan before applying infrastructure changes.

## Amazon EKS

The application is deployed to an Amazon EKS cluster.

| Setting | Configuration |
|---|---|
| Cluster | `tech-challenge-2-eks` |
| AWS Region | `us-east-2` |
| Managed node group | `tc2-nodes` |
| Worker instance type | `t3.small` |
| Minimum nodes | 1 |
| Maximum nodes | 4 |

The application is packaged using Helm at:

`helm/tech-challenge-2/`

Validate the chart:

```bash
helm lint helm/tech-challenge-2
```

Inspect Kubernetes resources:

```bash
kubectl get nodes -o wide
kubectl get pods -n default -o wide
kubectl get deployments -n default
kubectl get services -n default
kubectl get ingress -n default
```

## Application Autoscaling - HPA

The Kubernetes Horizontal Pod Autoscaler adjusts application replicas based on CPU utilization.

| Setting | Value |
|---|---:|
| Minimum replicas | 1 |
| Maximum replicas | 12 |
| CPU utilization target | 50% |

Check the current configuration:

```bash
kubectl get hpa -n default
```

## Infrastructure Autoscaling - Cluster Autoscaler

Cluster Autoscaler monitors unschedulable pods and requests additional worker nodes from the AWS Auto Scaling Group when existing capacity is insufficient.

Configuration includes:

- Minimum node count: 1
- Maximum node count: 4
- Auto Scaling Group discovery using Kubernetes tags
- IAM Roles for Service Accounts (IRSA)
- Kubernetes RBAC permissions

Supporting manifests:

- `cluster-autoscaler-deployment.yaml`
- `cluster-autoscaler-rbac.yaml`

Inspect the autoscaler:

```bash
kubectl get deployment cluster-autoscaler -n kube-system
kubectl logs deployment/cluster-autoscaler -n kube-system --tail=50
kubectl get nodes
```

### Verified Autoscaling Test

A temporary Kubernetes workload was created with CPU requests that could not initially fit on the available worker nodes.

Cluster Autoscaler detected the unschedulable pods and successfully requested additional AWS worker capacity.

Observed results:

- The worker node group increased from 2 to 4 nodes.
- All three temporary test pods reached `Running`.
- The new worker nodes joined the EKS cluster and reached `Ready`.
- Autoscaler logs confirmed a successful scale-up operation.
- The temporary test deployment was deleted after verification.

This demonstrated that Kubernetes scheduling pressure could trigger additional AWS worker capacity.

## Jenkins CI/CD

The Jenkins pipeline is defined in the root-level `Jenkinsfile`.

The pipeline automates:

1. Retrieving application source code from GitHub.
2. Authenticating with AWS.
3. Building the Docker image.
4. Authenticating with Amazon ECR.
5. Publishing the image to ECR.
6. Deploying the application to EKS using Helm.
7. Verifying the Kubernetes deployment.

The Jenkins pipeline completed successfully, including the image build, ECR publishing, and Helm deployment.

## GitOps - GitHub Actions and Argo CD

The GitOps workflow is maintained on the `gitops` branch.

Workflow file:

`.github/workflows/gitops-build.yml`

### GitHub Actions

When relevant application, Docker, Helm, or workflow files change, GitHub Actions:

1. Checks out the GitOps branch.
2. Assumes an AWS IAM role using GitHub OIDC.
3. Builds the Docker image.
4. Pushes the image to Amazon ECR.
5. Updates the image tag in Helm `values.yaml`.
6. Commits the updated deployment configuration to Git.

### Argo CD

Argo CD monitors the GitOps repository and synchronizes the Helm application with the EKS cluster.

Application manifest:

`gitops/argocd-application.yaml`

Automated synchronization and self-healing are enabled.

Verify the application:

```bash
kubectl get application tech-challenge-2 -n argocd
```

Verified state:

- Sync status: `Synced`
- Health status: `Healthy`

This demonstrates Git as the source of truth for the desired Kubernetes application configuration.

## Security

Security-related implementation includes:

- AWS IAM roles for automation and infrastructure access.
- GitHub OIDC authentication instead of long-lived AWS access keys in GitHub Actions.
- Scoped ECR permissions for image publishing.
- IRSA for Cluster Autoscaler AWS access.
- Kubernetes RBAC for cluster permissions.
- Exclusion of sensitive credentials and generated Terraform state from source control.

Never commit AWS credentials, passwords, personal access tokens, or other secrets.

## Repository Structure

```text
tech-challenge-2/
├── .github/
│   └── workflows/
│       └── gitops-build.yml
├── app/
│   ├── app.py
│   └── requirements.txt
├── docker/
│   └── Dockerfile
├── gitops/
│   └── argocd-application.yaml
├── helm/
│   └── tech-challenge-2/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── terraform/
├── Jenkinsfile
├── cluster-autoscaler-deployment.yaml
├── cluster-autoscaler-rbac.yaml
├── .dockerignore
└── README.md
```

## Deployment Verification

The following commands were used to inspect the deployed platform:

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get deployment tech-challenge-2 -n default
kubectl get hpa -n default
kubectl get ingress -n default
kubectl get deployment cluster-autoscaler -n kube-system
kubectl get application tech-challenge-2 -n argocd
```

The application health endpoint returned:

```json
{"status":"healthy"}
```

The project was verified through:

- Local Docker container health check.
- Local homepage HTTP 200 response.
- Successful Jenkins pipeline execution.
- Successful GitHub Actions image build and publishing.
- Successful Argo CD synchronization.
- Healthy EKS application deployment.
- Successful Cluster Autoscaler scale-up test.

## Skills Demonstrated

This project provided practical experience with:

- AWS infrastructure and IAM.
- Terraform and Infrastructure as Code.
- Docker image creation and container troubleshooting.
- Kubernetes and Amazon EKS administration.
- Helm deployments.
- Kubernetes services and ingress.
- Horizontal Pod Autoscaling.
- AWS Cluster Autoscaler and EC2 Auto Scaling Groups.
- Jenkins pipeline development.
- GitHub Actions automation.
- GitHub OIDC authentication.
- Argo CD and GitOps.
- Troubleshooting AWS permissions, Kubernetes RBAC, deployment failures, and autoscaling.

## Lessons Learned

This project reinforced that deploying an application to the cloud involves much more than building a container.

Infrastructure, permissions, networking, container registries, Kubernetes scheduling, and deployment automation all need to work together.

During implementation, I worked through AWS IAM permission issues, Kubernetes RBAC configuration, GitHub OIDC authentication, ECR publishing failures, and autoscaler configuration.

Working through these problems helped me understand how to troubleshoot a cloud deployment instead of simply relying on a successful deployment command.

My goal was to understand what each component does, why it is needed, and how the components work together in a real deployment environment.

---

**Project:** AWS EKS Deployment Platform  
**Author:** Aaron Mercado  
**GitHub:** [MercadoCloud](https://github.com/MercadoCloud)

**Project status:** Application deployed and health-checked; Jenkins and GitHub Actions pipelines successfully executed; Argo CD synchronized and healthy; Cluster Autoscaler scale-up successfully tested.


