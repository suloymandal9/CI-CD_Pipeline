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

---

# PART 3 — Practical Implementation

## 25. Jenkins Master–Agent Architecture

The first stage of the practical implementation is to configure a distributed Jenkins architecture using two AWS EC2 instances.

| Jenkins Master (Controller) | Jenkins Agent (Worker) |
|---|---|
| Manages Jenkins jobs | Executes Jenkins jobs |
| Hosts Jenkins dashboard | Executes build commands |
| Schedules pipeline tasks | Performs Docker operations |
| Manages credentials | Uses assigned credentials |
| 0 Executors | 2 Executors |

### Architecture

```text
Jenkins Master (AWS EC2)
    |
    |-- Ubuntu
    |-- Java
    |-- Jenkins
    |-- 0 Executors
    |
    ↓ SSH (Port 22)
    |
Jenkins Agent (AWS EC2)
    |
    |-- Ubuntu
    |-- Java
    |-- Docker
    |-- 2 Executors
    |
    ↓
Execute CI/CD Pipeline
```

**Why?**

To separate Jenkins job management from build execution, reduce the workload on the Master and improve scalability.

## 26. Create Jenkins Master EC2 Instance

Launch an EC2 instance with the following configuration:

| Configuration | Value |
|---|---|
| Instance Name | Jenkins-Master |
| Operating System | Ubuntu |
| Instance Type | t2.micro |
| Storage | 15 GB |
| Key Pair | Jenkins key pair |

### Security Group

| Type | Port | Source |
|---|---|---|
| SSH | 22 | My IP |
| Custom TCP | 8080 | My IP |

**Why?**

- Port 22 allows SSH access to the EC2 instance.
- Port 8080 allows access to the Jenkins dashboard.

## 27. Connect and Configure Jenkins Master

Connect to the EC2 instance using SSH.

```bash
ssh -i "jenkins-key.pem" ubuntu@<MASTER_PUBLIC_IP>
```

Update the system:

```bash
sudo apt update
sudo apt upgrade -y
```

Change the hostname:

```bash
sudo nano /etc/hostname
```

Set:

```text
jenkins-master
```

Reboot the instance:

```bash
sudo init 6
```

Reconnect and verify:

```bash
hostname
```

**Why?**

To easily identify the Jenkins Master instance.

## 28. Install Java on Jenkins Master

```bash
sudo apt install openjdk-17-jre -y
```

Verify:

```bash
java -version
```

**Why?**

Jenkins is a Java-based application and requires a supported Java runtime.

Java 17 is used in this lecture. The installed Java version must be compatible with the selected Jenkins version.

## 29. Install Jenkins on Master

Configure the official Jenkins package repository by following:

https://www.jenkins.io/doc/book/installing/linux/

Install Jenkins:

```bash
sudo apt update
sudo apt install jenkins -y
```

Enable and start Jenkins:

```bash
sudo systemctl enable jenkins
sudo systemctl start jenkins
```

Verify Jenkins status:

```bash
sudo systemctl status jenkins
```

**Why?**

Jenkins is responsible for managing and automating CI/CD pipelines.

## 30. Configure Jenkins Dashboard

Access Jenkins using:

```text
http://<MASTER_PUBLIC_IP>:8080
```

Retrieve the initial administrator password:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Complete the initial configuration:

- Unlock Jenkins.
- Install suggested plugins.
- Create administrator account.
- Start using Jenkins.

## 31. Create Jenkins Agent EC2 Instance

Launch a second EC2 instance.

| Configuration | Value |
|---|---|
| Instance Name | Jenkins-Agent |
| Operating System | Ubuntu |
| Instance Type | t2.micro |
| Storage | 15 GB |
| Key Pair | Existing Jenkins key pair |

### Security Group

| Type | Port | Source |
|---|---|---|
| SSH | 22 | Jenkins Master Security Group |

Temporarily allow SSH from My IP if direct access from the local computer is required during initial configuration.

**Why?**

The Jenkins Agent executes application builds and pipeline tasks assigned by the Master.

## 32. Configure Jenkins Agent

Connect to the Agent instance:

```bash
ssh -i "jenkins-key.pem" ubuntu@<AGENT_PUBLIC_IP>
```

Update the system:

```bash
sudo apt update
sudo apt upgrade -y
```

Change hostname:

```bash
sudo nano /etc/hostname
```

Set:

```text
jenkins-agent
```

Reboot:

```bash
sudo init 6
```

Reconnect and verify:

```bash
hostname
```

## 33. Install Java on Jenkins Agent

```bash
sudo apt install openjdk-17-jre -y
```

Verify:

```bash
java -version
```

**Why?**

The Jenkins Agent requires a compatible Java runtime to execute the Jenkins agent process.

## 34. Install Docker on Jenkins Agent

```bash
sudo apt install docker.io -y
```

Start and enable Docker:

```bash
sudo systemctl start docker
sudo systemctl enable docker
```

Add the Ubuntu user to the Docker group:

```bash
sudo usermod -aG docker ubuntu
```

Reboot:

```bash
sudo init 6
```

Reconnect and verify:

```bash
docker --version
docker ps
```

**Why?**

Docker is installed on the Agent because the Agent will execute Docker image build and push operations during the CI pipeline.

Adding the Ubuntu user to the Docker group allows Docker commands to execute without sudo.

**Security Note:** Docker group membership provides root-equivalent privileges.

## 35. Configure SSH Authentication

On the Jenkins Agent:

```bash
sudo nano /etc/ssh/sshd_config
```

Verify the following settings:

```text
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys
```

Validate and reload SSH:

```bash
sudo sshd -t
sudo systemctl reload ssh
```

Verify:

```bash
sudo systemctl status ssh
```

**Why?**

To allow the Jenkins Master to connect to the Agent using SSH key-based authentication.

## 36. Generate SSH Key on Jenkins Master

On the Master instance:

```bash
ssh-keygen -t ed25519
```

Verify generated keys:

```bash
ls -la ~/.ssh
```

Generated files:

```text
id_ed25519
id_ed25519.pub
```

| Key | Purpose |
|---|---|
| id_ed25519 | Private key used for authentication |
| id_ed25519.pub | Public key shared with the Agent |

**Why?**

To establish SSH key-based authentication between the Jenkins Master and Agent.

## 37. Copy Master Public Key to Agent

On Jenkins Master:

```bash
cat ~/.ssh/id_ed25519.pub
```

Copy the public key.

On Jenkins Agent:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys
```

Append the Master's public key without removing existing keys.

Set permissions:

```bash
chmod 600 ~/.ssh/authorized_keys
```

**Why?**

The authorized_keys file contains the public keys permitted to authenticate with the Agent.

## 38. Verify Master-to-Agent SSH Connection

From Jenkins Master:

```bash
ssh ubuntu@<AGENT_PRIVATE_IP>
```

Verify the hostname:

```bash
hostname
```

Expected output:

```text
jenkins-agent
```

Exit:

```bash
exit
```

**Why use Private IP?**

To establish internal communication between both EC2 instances within the AWS VPC without requiring public IP communication.

## 39. Disable Executors on Jenkins Master

Navigate:

```text
Manage Jenkins
    → Nodes
    → Built-in Node
    → Configure
```

Set:

```text
Number of Executors = 0
```

**Why?**

The Master should manage and schedule jobs instead of executing application builds.

## 40. Configure Jenkins Agent Node

Navigate:

```text
Manage Jenkins
    → Nodes
    → New Node
```

Configure:

| Configuration | Value |
|---|---|
| Node Name | Jenkins-Agent |
| Type | Permanent Agent |
| Number of Executors | 2 |
| Remote Root Directory | /home/ubuntu |
| Labels | Jenkins-Agent |
| Usage | Use this node as much as possible |
| Launch Method | Launch agents via SSH |
| Host | Agent Private IP |

**Executor:** An execution slot that allows Jenkins to execute a build or pipeline task.

**Why two executors?**

To allow the Jenkins Agent to execute up to two executor-requiring tasks concurrently, depending on available system resources.

## 41. Configure SSH Credentials in Jenkins

Retrieve the private key from Jenkins Master:

```bash
cat ~/.ssh/id_ed25519
```

Configure Jenkins credentials:

| Configuration | Value |
|---|---|
| Kind | SSH Username with private key |
| ID | Jenkins-Agent-SSH |
| Username | ubuntu |
| Private Key | Master SSH Private Key |
| Passphrase | As configured during key generation |

Select the credentials and configure verified SSH host key authentication.

Save the configuration.

**Why?**

Jenkins uses these credentials to authenticate with the Agent and launch the Jenkins agent process.

**Security Note:** Never commit private keys or Jenkins credentials to GitHub.

## 42. Verify Jenkins Agent Connection

Navigate:

```text
Manage Jenkins
    → Nodes
    → Jenkins-Agent
```

Expected status:

```text
Online
```

This indicates that the Jenkins Master has successfully connected to the Agent.

## 43. Create Jenkins Test Pipeline

Navigate:

```text
Jenkins Dashboard
    → New Item
    → test-pipeline
    → Pipeline
```

Configure the pipeline:

```groovy
pipeline {
    agent {
        label 'Jenkins-Agent'
    }

    stages {
        stage('Hello World') {
            steps {
                echo 'Hello from Jenkins Agent'
                sh 'hostname'
                sh 'java -version'
                sh 'docker --version'
            }
        }
    }
}
```

Click:

```text
Apply → Save → Build Now
```

**Why?**

To verify that Jenkins can successfully execute pipeline tasks on the Agent instead of the Master.

## 44. Verify Pipeline Execution

Open the Jenkins Console Output.

Expected output:

```text
Hello from Jenkins Agent

jenkins-agent

openjdk version "17..."

Docker version ...

Finished: SUCCESS
```

Successful execution verifies:

- Master-to-Agent connectivity.
- Pipeline execution on Agent.
- Java installation.
- Docker installation.

## 45. Install Required Jenkins Plugins

Navigate:

```text
Manage Jenkins
    → Plugins
    → Available Plugins
```

| Plugin | Purpose |
|---|---|
| Pipeline | Create CI/CD pipelines |
| Git | Git repository integration |
| GitHub | GitHub integration |
| Maven Integration | Maven build integration |
| SonarQube Scanner | Static code analysis |
| Docker Pipeline | Docker pipeline operations |
| SSH Build Agents | Launch agents through SSH |
| SSH Agent | SSH support in pipeline tasks |
| Credentials Binding | Secure credential handling |

## 46. Jenkins Master–Agent Complete Workflow

```text
Developer
    ↓
Jenkins Master
    ↓
Schedule Pipeline Job
    ↓
Select Agent using Label
    ↓
SSH Connection
    ↓
Jenkins Agent
    ↓
Execute Pipeline Stages
    ↓
Return Build Status
    ↓
Jenkins Console Output
```

## 47. Interview Explanation — Jenkins Master–Agent Setup

After completing and verifying the setup, it can be explained as follows:
I configured a distributed Jenkins Master–Agent architecture using two Ubuntu EC2 instances on AWS.On the Master instance,
I installed Java and Jenkins to manage and schedule pipeline jobs.
On the Agent instance, I installed Java and Docker to execute build and containerization tasks.
I configured SSH key-based authentication between the Master and Agent using private IP communication.
I disabled executors on the Master and configured two executors on the Agent to separate job management from build execution.
Finally, I created a test pipeline using the Jenkins Agent label and verified successful execution through the Jenkins Console Output.
This architecture reduces the workload on the Jenkins Master and provides the foundation for distributed CI/CD pipeline execution.
