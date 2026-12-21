# End-to-End CI/CD Pipeline using Jenkins, Docker, AWS EKS and ArgoCD

## 1. Project Overview

The objective of this project is to build a complete automated CI/CD pipeline for a Java Spring Boot application using Jenkins, Maven, SonarQube, Docker, Trivy, Kubernetes, AWS EKS and ArgoCD.

Whenever a developer pushes changes to GitHub, the pipeline automatically builds, tests, analyzes, containerizes, scans and deploys the application to AWS EKS using the GitOps approach.

**Project Status:** Architecture and theoretical understanding completed. Practical implementation pending.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| Git & GitHub | Source code and configuration management |
| Jenkins | CI/CD pipeline automation |
| Maven | Application build and testing |
| SonarQube | Static code analysis |
| Docker | Application containerization |
| Docker Hub | Container image registry |
| Trivy | Container vulnerability scanning |
| Kubernetes | Container orchestration |
| AWS EC2 | Hosting Jenkins infrastructure |
| AWS EKS | Managed Kubernetes cluster |
| ArgoCD | GitOps-based application deployment |
| Slack / Email | Pipeline and deployment notifications |

## 3. Complete Project Architecture

```text
Developer
    ↓
GitHub Application Repository
    ↓
GitHub Webhook
    ↓
Jenkins CI Pipeline
    ↓
Pull Source Code
    ↓
Maven Build & Testing
    ↓
SonarQube Static Code Analysis
    ↓
Docker Image Build
    ↓
Push Image to Docker Hub
    ↓
Trivy Security Scan
    ↓
CI Pipeline Successful
    ↓
Trigger Jenkins CD Pipeline
    ↓
Update Image Tag in deployment.yaml
    ↓
Push Changes to GitOps Repository
    ↓
ArgoCD Detects Changes
    ↓
Synchronize Kubernetes Manifests
    ↓
Deploy Application on AWS EKS
    ↓
Slack / Email Notification
```

---

# PART 1 — Continuous Integration (CI)

## 4. Configure GitHub Webhook

Whenever a developer pushes application changes to the GitHub repository, a GitHub webhook automatically triggers the Jenkins CI pipeline.

**Why?**

To automate the build process without manually starting Jenkins jobs whenever application code changes.

```text
Developer → GitHub → Webhook → Jenkins
```

## 5. Pull Source Code from GitHub

Jenkins checks out the latest application source code from the GitHub application repository into its workspace.

**Why?**

Jenkins needs the application source code to perform building, testing and packaging.

**Jenkins Workspace:** A directory on the Jenkins agent where source code and build-related files are stored and processed.

## 6. Build and Test Application using Maven

Jenkins uses Maven to compile the Java source code, execute unit tests and generate a JAR artifact.

```bash
mvn clean package
```

| Maven Phase | Purpose |
|---|---|
| clean | Removes previous build files |
| compile | Compiles Java source code |
| test | Executes unit tests |
| package | Generates the JAR or WAR artifact |

Example generated artifact:

```text
target/employee-service.jar
```

**Why?**

To verify that the application builds successfully and passes the configured unit tests before deployment.

**Artifact:** The output generated after building an application, such as a JAR or WAR file.

## 7. Static Code Analysis using SonarQube

SonarQube analyzes application source code and related build information to identify code quality and security issues.

SonarQube helps identify:

- Bugs
- Security vulnerabilities
- Code smells
- Duplicate code
- Maintainability issues
- Insufficient test coverage

**Why?**

To maintain application code quality and prevent code that fails the required quality standards from progressing through the pipeline.

**Quality Gate:** A set of conditions that determines whether application code meets the required quality standards.

If the Quality Gate fails, Jenkins can be configured to stop the pipeline.

## 8. Build Docker Image

After generating the JAR artifact, Jenkins uses a Dockerfile to build a Docker image.

Example Dockerfile:

```dockerfile
FROM eclipse-temurin:17-jre

WORKDIR /app

COPY target/employee-service.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
```

Docker build command:

```bash
docker build -t suloy/employee-service:1 .
```

**Why?**

Docker packages the application, Java runtime and required runtime environment into a portable container image.

This allows the application to run consistently across different environments.

## 9. Push Docker Image to Docker Hub

Jenkins authenticates with Docker Hub using securely configured Jenkins credentials and pushes the generated Docker image.

```bash
docker push suloy/employee-service:1
```

Each Docker image is tagged using the Jenkins CI build number.

| Jenkins Build Number | Docker Image Tag |
|---|---|
| Build 1 | employee-service:1 |
| Build 2 | employee-service:2 |
| Build 3 | employee-service:3 |

**Why?**

Docker Hub acts as a centralized container image registry from which Kubernetes can pull application images.

Versioned image tags help with release tracking and application rollback.

## 10. Container Security Scanning using Trivy

Trivy scans Docker images to identify known security vulnerabilities in operating system packages and application dependencies.

```bash
trivy image suloy/employee-service:1
```

Vulnerability severity levels:

- Critical
- High
- Medium
- Low

Jenkins can be configured to fail the pipeline when high or critical vulnerabilities are detected.

```bash
trivy image --exit-code 1 \
  --severity HIGH,CRITICAL \
  suloy/employee-service:1
```

**Why?**

To prevent container images with unacceptable security vulnerabilities from being deployed.

**Production Best Practice:** Scan the Docker image before pushing it to the release registry.

### SonarQube vs Trivy

| SonarQube | Trivy |
|---|---|
| Analyzes application source code | Scans container images and dependencies |
| Identifies code quality issues | Identifies known security vulnerabilities |
| Uses Quality Gates | Uses vulnerability severity thresholds |
| Static code analysis | Container security scanning |

## 11. Complete CI Pipeline

The CI pipeline consists of the following stages:

```text
GitHub Webhook
    ↓
Source Code Checkout
    ↓
Maven Build and Testing
    ↓
SonarQube Analysis
    ↓
Docker Image Build
    ↓
Docker Hub Push
    ↓
Trivy Security Scan
```

Once all required CI stages are completed successfully, Jenkins automatically triggers the CD pipeline.

---

# PART 2 — Continuous Deployment (CD)

## 12. Automatically Trigger Jenkins CD Job

The project maintains two separate Jenkins jobs.

| Jenkins CI Job | Jenkins CD Job |
|---|---|
| Pull application source code | Pull GitOps repository |
| Build and test application | Update Docker image tag |
| Perform code analysis | Commit updated manifest |
| Build Docker image | Push changes to GitOps repository |
| Push and scan Docker image | Coordinate status notifications |

Once the CI pipeline completes successfully, it automatically triggers the CD pipeline and passes the generated Docker image tag.

Example:

```text
CI Build Number: 5

Docker Image: employee-service:5
```

**Why?**

To separate application build operations from deployment operations.

## 13. Maintain Two Separate GitHub Repositories

### Application Repository

```text
employee-application/
├── src/
├── pom.xml
├── Dockerfile
└── Jenkinsfile
```

Stores application source code, build configuration and CI pipeline configuration.

### GitOps Repository

```text
employee-gitops/
├── deployment.yaml
└── service.yaml
```

Stores Kubernetes deployment and service configurations.

**Why?**

To separate application source code from deployment configurations and implement the GitOps approach.

**GitOps:** An approach where Git acts as the single source of truth for the desired application and infrastructure configuration.

## 14. Update Kubernetes Deployment YAML

The Jenkins CD pipeline updates the Docker image tag inside the Kubernetes deployment manifest.

Example deployment.yaml:

```yaml
apiVersion: apps/v1
kind: Deployment

metadata:
  name: employee-service

spec:
  replicas: 2

  selector:
    matchLabels:
      app: employee-service

  template:
    metadata:
      labels:
        app: employee-service

    spec:
      containers:
        - name: employee-service
          image: suloy/employee-service:1
          ports:
            - containerPort: 8080
```

Suppose the CI pipeline generates a new Docker image with version 2.

Before:

```yaml
image: suloy/employee-service:1
```

After:

```yaml
image: suloy/employee-service:2
```

Jenkins commits and pushes the updated deployment manifest to the GitOps repository.

```bash
git add deployment.yaml
git commit -m "Updated image tag to version 2"
git push origin main
```

**Why?**

To inform ArgoCD which application version needs to be deployed.

Jenkins does not directly deploy the application to Kubernetes in this architecture. It updates the GitOps repository, and ArgoCD handles the actual deployment.

## 15. Configure ArgoCD

ArgoCD is a declarative GitOps continuous delivery tool for Kubernetes.

ArgoCD continuously monitors the GitOps repository and compares the desired state in GitHub with the actual state running in the Kubernetes cluster.

Example:

```text
GitHub Desired State : Version 2

EKS Actual State     : Version 1

ArgoCD Status        : OutOfSync
```

With automatic synchronization enabled, ArgoCD applies the updated Kubernetes manifest to the EKS cluster.

```text
GitHub Desired State : Version 2

EKS Actual State     : Version 2

ArgoCD Status        : Synced
```

**Why?**

To automatically synchronize application deployments with the configuration stored in GitHub without manually executing Kubernetes deployment commands.

## 16. Deploy Application on AWS EKS

Amazon Elastic Kubernetes Service (EKS) is an AWS-managed Kubernetes service used to deploy and manage containerized applications.

AWS manages the Kubernetes control plane, while application containers run on configured compute resources such as EC2 worker nodes.

```text
ArgoCD
    ↓
AWS EKS Cluster
    ↓
Kubernetes Deployment
    ↓
Application Pods
    ↓
Spring Boot Containers
```

Once ArgoCD applies the updated deployment manifest:

1. Kubernetes detects the updated image tag.
2. Kubernetes creates new Pods.
3. The new Pods pull the Docker image from Docker Hub.
4. Application containers start.
5. Old Pods are gradually replaced with new Pods.

**Why?**

Kubernetes provides container orchestration, scaling, self-healing, load distribution and automated application deployments.

## 17. Kubernetes Replicas and Pods

In the deployment.yaml file:

```yaml
replicas: 2
```

This instructs Kubernetes to maintain two replicas of the application Pod.

```text
        Kubernetes Service
                |
       -------------------
       |                 |
     Pod 1             Pod 2
       |                 |
  Spring Boot       Spring Boot
```

**Why use two Pods?**

- Improve application availability.
- Distribute incoming traffic.
- Reduce application downtime during deployments.
- Continue serving requests if one Pod fails and the other remains healthy.

Kubernetes automatically attempts to replace failed Pods to maintain the desired replica count.

## 18. Rolling Update

A rolling update gradually replaces old application Pods with new application Pods.

```text
Before Deployment:

Pod 1 → Version 1
Pod 2 → Version 1

During Deployment:

Pod 1 → Version 1
Pod 2 → Version 2

After Deployment:

Pod 1 → Version 2
Pod 2 → Version 2
```

**Why?**

To deploy a new application version while minimizing downtime.

Proper readiness probes, sufficient resources and rolling update configuration help achieve zero-downtime deployments.

## 19. Application Rollback

Suppose application version 3 contains a production issue.

The deployment manifest can be reverted to the previous stable version.

```yaml
image: suloy/employee-service:2
```

After committing the change to the GitOps repository, ArgoCD synchronizes the previous application version with the EKS cluster.

**Why?**

To restore a previous stable application version when a new release causes problems.

## 20. Slack or Email Notification

Jenkins or ArgoCD sends notifications to the development or DevOps team regarding pipeline and deployment status.

Example notification:

```text
Application: Employee Service

Build Number: 5

Docker Image: employee-service:5

Environment: AWS EKS

Deployment Status: Successful
```

Notifications can be configured for:

- Build success
- Build failure
- Quality Gate failure
- Security scan failure
- Deployment success
- Deployment failure

**Why?**

To inform the team about pipeline execution and deployment status without manually monitoring the pipeline.

Deployment success should only be reported after verifying ArgoCD synchronization and application health.

---

# 21. Jenkins vs ArgoCD

| Jenkins | ArgoCD |
|---|---|
| CI/CD automation tool | GitOps continuous delivery tool |
| Builds and tests applications | Deploys applications to Kubernetes |
| Integrates SonarQube and Trivy | Monitors GitOps repository |
| Builds and pushes Docker images | Synchronizes Kubernetes manifests |
| Updates GitOps repository | Compares desired and actual state |

```text
Jenkins → Prepares the application release

ArgoCD → Deploys the application release
```

# 22. CI vs CD

| Continuous Integration | Continuous Deployment |
|---|---|
| Source code checkout | Update deployment configuration |
| Application build | Update Docker image version |
| Unit testing | Push changes to GitOps repository |
| Static code analysis | ArgoCD synchronization |
| Docker image creation | Kubernetes deployment |
| Security scanning | Deployment notification |

# 23. Project Benefits

- Automated software delivery lifecycle.
- Reduced manual intervention.
- Consistent application deployments.
- Automated application testing.
- Improved code quality.
- Container security scanning.
- GitOps-based deployment.
- Application version management.
- High availability and self-healing.
- Rolling updates and rollback.
- Automated pipeline notifications.

# 24. Interview Explanation

The following explanation can be used after completing the practical implementation.

I implemented an end-to-end CI/CD pipeline for a Java Spring Boot application using Jenkins, Maven, SonarQube, Docker, Trivy, ArgoCD and AWS EKS.

Whenever a developer pushes changes to the GitHub application repository, a webhook automatically triggers the Jenkins CI pipeline.

Jenkins pulls the latest source code, builds and tests the application using Maven and generates a JAR artifact. After that, SonarQube performs static code analysis to identify bugs, security vulnerabilities and code quality issues.

Jenkins then builds a Docker image, tags it using the build number and pushes it to Docker Hub. Trivy is integrated to scan the Docker image for known security vulnerabilities.

Once the CI pipeline completes successfully, Jenkins automatically triggers the CD pipeline.

The CD pipeline updates the Docker image tag inside the Kubernetes deployment YAML file and pushes the updated manifest to a separate GitOps repository.

ArgoCD continuously monitors the GitOps repository and automatically synchronizes the updated Kubernetes manifests with the AWS EKS cluster.

Kubernetes performs a rolling update to deploy the new application version while minimizing downtime.

Finally, Slack or email notifications inform the team about pipeline and deployment status.

This architecture automates the complete software delivery lifecycle and integrates code quality, security scanning, containerization and GitOps-based deployment.

# 25. Practical Implementation Checklist

## Phase 1 — Infrastructure Setup

- [ ] Prepare Spring Boot application
- [ ] Create GitHub application repository
- [ ] Launch AWS EC2 instance
- [ ] Configure IAM and networking
- [ ] Install Java, Git, Maven and Docker
- [ ] Install and configure Jenkins

## Phase 2 — Continuous Integration

- [ ] Configure GitHub webhook
- [ ] Create Jenkins CI pipeline
- [ ] Configure Maven build and testing
- [ ] Install and integrate SonarQube
- [ ] Configure SonarQube Quality Gate
- [ ] Create Dockerfile
- [ ] Build and tag Docker image
- [ ] Configure Docker Hub credentials
- [ ] Integrate Trivy security scanning
- [ ] Push Docker image to Docker Hub

## Phase 3 — Kubernetes and AWS EKS

- [ ] Install AWS CLI
- [ ] Install kubectl
- [ ] Install eksctl
- [ ] Create AWS EKS cluster
- [ ] Configure worker nodes
- [ ] Create deployment.yaml
- [ ] Create service.yaml
- [ ] Verify application deployment

## Phase 4 — Continuous Deployment and GitOps

- [ ] Create GitOps repository
- [ ] Install ArgoCD
- [ ] Connect ArgoCD with GitOps repository
- [ ] Configure automatic synchronization
- [ ] Create Jenkins CD pipeline
- [ ] Configure automatic image tag updates
- [ ] Configure CI-to-CD pipeline triggering
- [ ] Verify automated application deployment

## Phase 5 — Testing and Monitoring

- [ ] Configure Slack or email notifications
- [ ] Test complete CI/CD pipeline
- [ ] Test pipeline failure scenarios
- [ ] Verify rolling updates
- [ ] Test application rollback
- [ ] Verify application health
- [ ] Clean up unused AWS resources

---

# Conclusion

This project demonstrates a complete DevOps workflow using CI/CD automation, containerization, security scanning, Kubernetes orchestration, AWS cloud infrastructure and GitOps-based application deployment.
