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


---


---

# PART 4 — Jenkins CI Pipeline Implementation

## 48. Install Required Jenkins Plugins

After configuring the Jenkins Master–Agent architecture, install the required plugins for application building and testing.

Navigate:

```text
Manage Jenkins
    → Plugins
    → Available Plugins
```

Install the following plugins if they are not already installed:

| Plugin | Purpose |
|---|---|
| Maven Integration | Integrates Maven with Jenkins |
| Pipeline Maven Integration | Supports Maven operations inside Jenkins pipelines |
| Eclipse Temurin Installer | Automatically installs and configures JDK versions |
| Workspace Cleanup | Cleans the Jenkins workspace using cleanWs() |

**Why?**

To configure the required build tools and execute Java application builds through Jenkins pipelines.

## 49. Configure Maven Installation in Jenkins

Navigate:

```text
Manage Jenkins
    → Tools
    → Maven Installations
    → Add Maven
```

Configure:

| Configuration | Value |
|---|---|
| Name | Maven3 |
| Install Automatically | Enable |
| Version | Required Maven version |

Click Apply and Save.
The configured Maven name will be referenced inside the Jenkinsfile.

```groovy
tools {
    maven 'Maven3'
}
```

**Why?**

Jenkins can automatically install and configure Maven on the Agent without manually installing it on every build server.
Maven is responsible for compiling, testing and packaging the Java application.

## 50. Configure JDK Installation in Jenkins

Navigate:

```text
Manage Jenkins
    → Tools
    → JDK Installations
    → Add JDK
```

Configure:

| Configuration | Value |
|---|---|
| Name | Java17 |
| Install Automatically | Enable |
| Installer | Install from adoptium.net |
| JDK Version | 17.0.5+8 (lecture version) |

Click Apply and Save.

Reference the configured JDK inside the Jenkinsfile:

```groovy
tools {
    jdk 'Java17'
}
```

**Why?**

The JDK provides the Java compiler and runtime required to build and test the Java application.
For practical use, select a currently supported Java 17 patch version rather than the older lecture version.

### JRE vs JDK in Jenkins

| JRE | JDK |
|---|---|
| Runs Java applications | Develops, compiles and runs Java applications |
| Runs the Jenkins Agent process | Builds the Java application |
| Does not include Java compiler | Includes Java compiler |

## 51. Generate GitHub Personal Access Token

Navigate to GitHub:

```text
GitHub
    → Settings
    → Developer Settings
    → Personal Access Tokens
    → Tokens (classic)
    → Generate New Token
```

Configure:

| Configuration | Value |
|---|---|
| Token Name | Jenkins-GitHub |
| Expiration | Required expiration period |
| Repository Permission | repo, if private repository access is required |

Generate the token and store it securely.

**Why?**

Jenkins requires authentication to access private GitHub repositories and perform authorized Git operations.

A Personal Access Token (PAT) acts as an authentication credential instead of using the GitHub account password.

**Security Note:** Never expose the GitHub token or commit it to the GitHub repository. Prefer narrowly scoped permissions wherever possible.

## 52. Configure GitHub Credentials in Jenkins

Navigate:

```text
Manage Jenkins
    → Credentials
    → System
    → Global Credentials
    → Add Credentials
```

Configure:

| Configuration | Value |
|---|---|
| Kind | Username with password |
| Username | GitHub username |
| Password | GitHub Personal Access Token |
| ID | github |
| Description | GitHub Credentials |

Click Create.

The credential ID will be referenced inside the Jenkins pipeline.

```groovy
credentialsId: 'github'
```

**Why?**

Jenkins Credentials securely stores authentication information and allows pipelines to access GitHub without hardcoding usernames and tokens inside the Jenkinsfile.

## 53. Create Jenkinsfile in Application Repository

Open the Register App GitHub application repository.
Create a new file named:

```text
Jenkinsfile
```

Application repository structure:

```text
Register-App/
├── src/
├── pom.xml
└── Jenkinsfile
```

**What is a Jenkinsfile?**

A Jenkinsfile is a text file containing the definition of a Jenkins pipeline.

It defines:

- Jenkins Agent
- Required tools
- Pipeline stages
- Build commands
- Testing commands
- Deployment operations

**Why?**

To manage CI/CD pipeline configuration alongside application source code using version control.
This approach is known as Pipeline as Code.

## 54. Define Jenkins Agent in Pipeline

```groovy
pipeline {
    agent {
        label 'Jenkins-Agent'
    }
}
```

**Why?**

The Agent label instructs Jenkins to execute the pipeline on the configured Jenkins Agent instead of the Jenkins Master.

The label must match the label configured during the Master–Agent setup.

```text
Jenkins Master
      ↓
Schedule Pipeline
      ↓
Jenkins-Agent
      ↓
Execute Pipeline
```

## 55. Configure Maven and JDK in Jenkinsfile

```groovy
tools {
    jdk 'Java17'
    maven 'Maven3'
}
```

**Why?**

The tools block instructs Jenkins to make the configured JDK and Maven installations available in the pipeline execution environment.

| Tool Name | Purpose |
|---|---|
| Java17 | Compile and run Java application |
| Maven3 | Build, test and package application |

These names must exactly match the names configured under Manage Jenkins → Tools.

## 56. Stage 1 — Cleanup Workspace

```groovy
stage('Cleanup Workspace') {
    steps {
        cleanWs()
    }
}
```

**What is a Jenkins Workspace?**

A workspace is a directory on the Jenkins Agent where application source code, generated artifacts and build-related files are stored.

**Why?**

To remove files from previous builds and ensure that the current pipeline starts with a clean workspace.

The cleanWs() function is provided by the Workspace Cleanup plugin.

## 57. Stage 2 — Checkout from SCM

```groovy
stage('Checkout from SCM') {
    steps {
        git branch: 'main',
            credentialsId: 'github',
            url: 'https://github.com/YOUR_USERNAME/Register-App.git'
    }
}
```

**What is SCM?**

SCM stands for Source Code Management.

Git and GitHub are used to manage application source code and track changes.

**Why?**

Jenkins needs to pull the latest application source code from the GitHub repository before building and testing the application.

| Parameter | Purpose |
|---|---|
| branch | Specifies the GitHub branch |
| credentialsId | References stored GitHub credentials |
| url | Specifies the application repository |

## 58. Stage 3 — Build Application using Maven

```groovy
stage('Build Application') {
    steps {
        sh 'mvn clean package'
    }
}
```

The Maven command performs the following operations:

| Operation | Purpose |
|---|---|
| clean | Removes previous Maven build files |
| compile | Compiles Java source code |
| test | Executes configured unit tests |
| package | Generates the application artifact |

The generated artifact is stored inside the target directory.

```text
Register-App/
├── src/
├── pom.xml
├── Jenkinsfile
└── target/
    └── register-app.jar
```

The actual artifact name depends on the Maven pom.xml configuration.

**Why?**

To compile the application and generate a deployable artifact.

## 59. Stage 4 — Test Application

```groovy
stage('Test Application') {
    steps {
        sh 'mvn test'
    }
}
```

**Why?**

To execute the configured unit tests and verify application functionality before proceeding to subsequent CI pipeline stages.

If the tests fail, Maven returns a non-zero exit code, causing Jenkins to fail the stage.

**Important:** The mvn clean package command already executes configured unit tests. The separate mvn test stage follows the lecture but may repeat test execution.

## 60. Complete Jenkinsfile

```groovy
pipeline {
    agent {
        label 'Jenkins-Agent'
    }

    tools {
        jdk 'Java17'
        maven 'Maven3'
    }

    options {
        skipDefaultCheckout()
    }

    stages {

        stage('Cleanup Workspace') {
            steps {
                cleanWs()
            }
        }

        stage('Checkout from SCM') {
            steps {
                git branch: 'main',
                    credentialsId: 'github',
                    url: 'https://github.com/YOUR_USERNAME/Register-App.git'
            }
        }

        stage('Build Application') {
            steps {
                sh 'mvn clean package'
            }
        }

        stage('Test Application') {
            steps {
                sh 'mvn test'
            }
        }
    }
}
```

The skipDefaultCheckout() option prevents Jenkins from automatically checking out application source code before the explicitly defined cleanup and checkout stages.

Replace the example repository URL with the actual GitHub application repository URL.

Commit and save the Jenkinsfile in the main branch.

## 61. Create Jenkins CI Pipeline Job

Navigate:

```text
Jenkins Dashboard
    → New Item
```

Configure:

| Configuration | Value |
|---|---|
| Job Name | register-app-ci |
| Job Type | Pipeline |

Click OK.

**Why?**

This Jenkins job will execute the CI pipeline defined inside the application's Jenkinsfile.

## 62. Configure Build Discarder

Under the Jenkins job configuration, enable:

```text
Discard Old Builds
```

Configure:

| Configuration | Value |
|---|---|
| Strategy | Log Rotation |
| Max Number of Builds to Keep | 2 |

**Why?**

To automatically remove older build records and reduce unnecessary Jenkins disk storage consumption.

Only the configured number of recent build records will be retained, subject to Jenkins retention rules.

## 63. Configure Pipeline Script from SCM

Under the Pipeline section, configure:

| Configuration | Value |
|---|---|
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | Register App GitHub repository URL |
| Credentials | github |
| Branch Specifier | */main |
| Script Path | Jenkinsfile |

Click Apply and Save.

**Why?**

Instead of manually writing the pipeline script inside the Jenkins dashboard, Jenkins retrieves the Jenkinsfile directly from the GitHub repository.

This allows pipeline changes to be tracked and managed through Git.

### Pipeline Script vs Pipeline Script from SCM

| Pipeline Script | Pipeline Script from SCM |
|---|---|
| Written inside Jenkins dashboard | Stored inside GitHub repository |
| Managed through Jenkins UI | Managed through Git version control |
| Suitable for simple testing | Suitable for version-controlled CI/CD pipelines |

## 64. Execute Jenkins CI Pipeline

Navigate:

```text
Jenkins Dashboard
    → register-app-ci
    → Build Now
```

Jenkins performs the following operations:

```text
Read Jenkinsfile from GitHub
            ↓
Allocate Jenkins Agent
            ↓
Configure JDK and Maven
            ↓
Cleanup Workspace
            ↓
Checkout Source Code
            ↓
Build Application
            ↓
Test Application
            ↓
CI Build Status
```

**Why?**

To verify that the initial CI pipeline can successfully retrieve, build and test the Java application.

At this stage, the pipeline is triggered manually using Build Now. GitHub webhook integration will be configured separately.

## 65. Verify Jenkins Pipeline Execution

Open:

```text
register-app-ci
    → Build Number
    → Console Output
```

Expected output:

```text
Cleanup Workspace        SUCCESS
Checkout from SCM        SUCCESS
Build Application        SUCCESS
Test Application         SUCCESS

BUILD SUCCESS

Finished: SUCCESS
```

Successful execution confirms:

- Jenkins can access the GitHub repository.
- The Jenkinsfile can be retrieved successfully.
- The pipeline executes on Jenkins Agent.
- JDK and Maven are configured correctly.
- Workspace cleanup is working.
- Application source code checkout is successful.
- Application artifact is generated.
- Configured unit tests pass.

## 66. Complete CI Pipeline Workflow — Current Implementation

```text
GitHub Application Repository
            ↓
        Jenkinsfile
            ↓
      Jenkins CI Job
            ↓
      Jenkins Master
            ↓
      Jenkins Agent
            ↓
      JDK 17 + Maven
            ↓
      Cleanup Workspace
            ↓
      Checkout from SCM
            ↓
      Build Application
            ↓
      Test Application
            ↓
      Build Successful
```

## 67. Interview Explanation — Jenkins CI Pipeline

After completing and verifying the practical implementation:
After configuring the Jenkins Master–Agent architecture, I configured Maven and JDK 17 under Jenkins Global Tool Configuration.
I generated a GitHub Personal Access Token and securely stored it inside Jenkins Credentials to authenticate with the application repository.
I created a Jenkinsfile inside the GitHub application repository and implemented the Pipeline as Code approach.
Inside the Jenkinsfile, I configured the Jenkins Agent label, JDK and Maven tools, and defined four pipeline stages: workspace cleanup, source code checkout, application build and application testing.
I created a Jenkins CI job named register-app-ci and configured Pipeline Script from SCM so that Jenkins could retrieve the Jenkinsfile directly from GitHub.
I also configured build retention to keep two recent builds and reduce unnecessary disk usage.
Finally, I manually triggered the CI pipeline and verified successful application building and testing through the Jenkins Console Output.
This provides the foundation for integrating SonarQube, Docker, Trivy and automated deployment in the upcoming pipeline stages.




# PART 5 — SonarQube Server Setup on AWS EC2

## 68. Introduction to SonarQube

SonarQube is a static code analysis tool used to analyze application source code for quality and security issues.

SonarQube helps identify:
- Bugs
- Code smells
- Security vulnerabilities
- Duplicate code
- Maintainability issues
- Insufficient test coverage

**Why?**

To improve application code quality and prevent code that does not meet the required quality standards from progressing through the CI/CD pipeline.

### SonarQube Position in CI Pipeline

```text
GitHub Application Repository
            ↓
Jenkins CI Pipeline
            ↓
Source Code Checkout
            ↓
Maven Build
            ↓
Application Testing
            ↓
SonarQube Analysis
            ↓
Quality Gate
            ↓
Docker Image Build
            ↓
Trivy Security Scan
            ↓
Docker Hub
```

## 69. Create SonarQube EC2 Instance

Launch a separate EC2 instance to host the SonarQube server.

Navigate:

```text
AWS Console
    → EC2
    → Instances
    → Launch Instance
```

Configure:

| Configuration | Value |
|---|---|
| Instance Name | SonarQube-Ubuntu |
| Operating System | Ubuntu Server |
| Instance Type | t3.medium |
| Storage | 15 GB |
| Key Pair | Existing key pair |

### Security Group Configuration

| Type | Port | Source |
|---|---|---|
| SSH | 22 | My IP |
| Custom TCP | 9000 | My IP |
| Custom TCP | 9000 | Jenkins Agent Security Group |

**Why use t3.medium?**

SonarQube uses Elasticsearch internally for indexing and searching analysis data. Both SonarQube and PostgreSQL require sufficient memory and CPU resources.

A t2.micro instance may not provide sufficient resources to run these services together.

**Why port 9000?**

SonarQube's web interface and API listen on port 9000 by default.

The Jenkins Agent also requires access to this port when SonarQube integration is configured.

## 70. SonarQube Server Architecture

```text
Jenkins Master (AWS EC2)
            ↓
Jenkins Agent (AWS EC2)
            |
            |-- Maven Build
            |-- Application Testing
            |-- SonarQube Scanner (planned)
            |
            ↓ Port 9000
SonarQube Server (AWS EC2)
            |
            |-- Java 17
            |-- SonarQube
            |-- Elasticsearch
            |
            ↓ Port 5432
       PostgreSQL
```

| Component | Purpose |
|---|---|
| Jenkins Master | Manages and schedules pipeline jobs |
| Jenkins Agent | Executes build, test and analysis tasks |
| SonarQube | Processes and reports code quality analysis |
| Elasticsearch | Handles internal indexing and searching |
| PostgreSQL | Stores persistent SonarQube data |

**Why use a separate EC2 instance?**

To separate code analysis workloads from Jenkins build operations and avoid unnecessary resource consumption on the Jenkins Master and Agent.

## 71. Connect to SonarQube EC2 Instance

Connect using SSH:

```bash
ssh -i "jenkins-key.pem" ubuntu@<SONARQUBE_PUBLIC_IP>
```

Update Ubuntu:

```bash
sudo apt update
sudo apt upgrade -y
```

| Command | Purpose |
|---|---|
| apt update | Updates available package information |
| apt upgrade | Updates installed software packages |

**Why?**

To prepare the Ubuntu server before installing SonarQube and its required dependencies.

## 72. Install PostgreSQL Database

PostgreSQL is an open-source relational database management system.

SonarQube uses PostgreSQL to store:

- Project information
- Code analysis results
- User information
- Quality Gate configurations
- Application settings

### Add PostgreSQL Repository

```bash
sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
```

Add the repository signing key:

```bash
wget -qO- https://www.postgresql.org/media/keys/ACCC4CF8.asc | sudo tee /etc/apt/trusted.gpg.d/pgdg.asc
```

Update package information:

```bash
sudo apt update
```

Install PostgreSQL:

```bash
sudo apt-get -y install postgresql postgresql-contrib
```

Enable PostgreSQL:

```bash
sudo systemctl enable postgresql
```

Start PostgreSQL:

```bash
sudo systemctl start postgresql
```

Verify:

```bash
sudo systemctl status postgresql
```

Expected status:

```text
Active: active (running)
```

**Why?**

PostgreSQL provides persistent storage for SonarQube's application data and analysis results.

**Compatibility Note:** These repository commands follow the lecture. Installing PostgreSQL without specifying a version may install a newer version that is incompatible with SonarQube 9.9. Verify compatibility and select a supported PostgreSQL version before installation.

## 73. Create PostgreSQL Database and User

Switch to the PostgreSQL administrator account:

```bash
sudo -iu postgres
```

Create a dedicated database user:

```bash
createuser sonar
```

Open PostgreSQL shell:

```bash
psql
```

Configure the database user password:

```sql
ALTER USER sonar WITH ENCRYPTED PASSWORD '<STRONG_PASSWORD>';
```

Create the SonarQube database:

```sql
CREATE DATABASE sonarqube OWNER sonar;
```

Grant database privileges:

```sql
GRANT ALL PRIVILEGES ON DATABASE sonarqube TO sonar;
```

Exit PostgreSQL:

```sql
\q
```

Exit the PostgreSQL user:

```bash
exit
```

### Database Configuration

| Configuration | Value |
|---|---|
| Database Engine | PostgreSQL |
| Database Name | sonarqube |
| Database User | sonar |
| Database Password | Configured password |
| Database Port | 5432 |
| Database Host | localhost |

**Why create a separate database user?**

To allow SonarQube to access its own database without using the PostgreSQL administrator account.

This follows the principle of least privilege.

## 74. Install Java 17 on SonarQube Server

SonarQube requires a compatible Java runtime to execute its server processes.

The lecture uses Eclipse Temurin JDK 17.

Switch to root:

```bash
sudo bash
```

Create the keyrings directory if required:

```bash
mkdir -p /etc/apt/keyrings
```

Download the Adoptium repository key:

```bash
wget -O - https://packages.adoptium.net/artifactory/api/gpg/key/public | tee /etc/apt/keyrings/adoptium.asc
```

Add the Adoptium repository:

```bash
echo "deb [signed-by=/etc/apt/keyrings/adoptium.asc] https://packages.adoptium.net/artifactory/deb $(awk -F= '/^VERSION_CODENAME/{print$2}' /etc/os-release) main" | tee /etc/apt/sources.list.d/adoptium.list
```

Update package information:

```bash
apt update
```

Install Java 17:

```bash
apt install temurin-17-jdk -y
```

Select the Java version if multiple versions are installed:

```bash
update-alternatives --config java
```

Verify:

```bash
java --version
```

Exit root:

```bash
exit
```

**Why?**

SonarQube is a Java-based application and requires a compatible Java runtime.

Java 17 is used for the SonarQube 9.9 lecture configuration.

## 75. Configure Linux File and Process Limits

SonarQube uses Elasticsearch internally, which requires sufficient Linux system resources.

Open the configuration file:

```bash
sudo vim /etc/security/limits.conf
```

Add:

```text
sonar    -    nofile    131072
sonar    -    nproc     8192
```

| Parameter | Purpose |
|---|---|
| nofile | Maximum number of open file descriptors |
| nproc | Maximum number of processes or threads |
| sonar | Dedicated SonarQube Linux service user |

**Why?**

To provide sufficient file descriptor and process limits for SonarQube and Elasticsearch operations.

The username must match the Linux service account created during SonarQube installation.

## 76. Configure Linux Kernel Parameters

Open:

```bash
sudo vim /etc/sysctl.conf
```

Configure:

```text
vm.max_map_count = 524288
fs.file-max = 131072
```

Apply the changes:

```bash
sudo sysctl -p
```

Verify:

```bash
sysctl vm.max_map_count
sysctl fs.file-max
```

Reboot the server:

```bash
sudo reboot
```

Reconnect using SSH.

### What is vm.max_map_count?

It controls the maximum number of memory mapping areas that a Linux process can have.

Elasticsearch uses memory mapping for internal indexing and search operations.

### What is fs.file-max?

It controls the maximum number of file handles that the Linux kernel can allocate system-wide.

**Why?**

To satisfy the Linux system requirements of SonarQube and Elasticsearch and prevent startup failures caused by insufficient resource limits.

## 77. Download and Install SonarQube

Lecture version:

```text
SonarQube 9.9.0.65466
```

Download SonarQube:

```bash
sudo wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-9.9.0.65466.zip
```

Install unzip:

```bash
sudo apt install unzip -y
```

Extract SonarQube:

```bash
sudo unzip sonarqube-9.9.0.65466.zip -d /opt
```

Rename the installation directory:

```bash
sudo mv /opt/sonarqube-9.9.0.65466 /opt/sonarqube
```

Installation directory:

```text
/opt/sonarqube
```

### SonarQube Directory Structure

```text
/opt/sonarqube/
├── bin/
├── conf/
├── data/
├── extensions/
├── logs/
├── lib/
└── temp/
```

| Directory | Purpose |
|---|---|
| bin | SonarQube execution scripts |
| conf | Configuration files |
| data | Internal application and Elasticsearch data |
| extensions | Plugins and extensions |
| logs | SonarQube log files |
| lib | Application libraries |
| temp | Temporary files |

**Why use /opt?**

The /opt directory is commonly used to store optional third-party software installed separately from the operating system's standard packages.

**Version Note:** SonarQube 9.9.0 is an older lecture version. For a new production deployment, use a supported release and verify its Java, PostgreSQL and operating system requirements.

## 78. Create Dedicated SonarQube Linux User

Create a Linux group:

```bash
sudo groupadd sonar
```

Create a Linux user:

```bash
sudo useradd -c "user to run SonarQube" -d /opt/sonarqube -g sonar sonar
```

Change ownership of the SonarQube installation directory:

```bash
sudo chown -R sonar:sonar /opt/sonarqube
```

Verify:

```bash
ls -ld /opt/sonarqube
```

| Command | Purpose |
|---|---|
| groupadd | Creates a Linux group |
| useradd | Creates a Linux user |
| chown | Changes file and directory ownership |
| -R | Applies changes recursively |

**Why?**

SonarQube should run using a dedicated non-root Linux user.

This improves security and prevents SonarQube from having unnecessary root-level permissions.

### PostgreSQL User vs Linux User

| PostgreSQL User | Linux User |
|---|---|
| sonar | sonar |
| Authenticates with PostgreSQL | Runs SonarQube processes |
| Accesses database | Accesses Linux files and directories |
| Created using createuser | Created using useradd |

Although both users have the same name, they are separate accounts with different responsibilities.

## 79. Configure SonarQube Database Connection

Open the SonarQube configuration file:

```bash
sudo vim /opt/sonarqube/conf/sonar.properties
```

Configure:

```properties
sonar.jdbc.username=sonar
sonar.jdbc.password=<STRONG_PASSWORD>
sonar.jdbc.url=jdbc:postgresql://localhost:5432/sonarqube
```

Replace the password placeholder with the configured PostgreSQL password.

Restrict access to the configuration file:

```bash
sudo chmod 600 /opt/sonarqube/conf/sonar.properties
```

### Configuration Explanation

| Property | Purpose |
|---|---|
| sonar.jdbc.username | PostgreSQL database username |
| sonar.jdbc.password | PostgreSQL database password |
| sonar.jdbc.url | Database connection URL |

JDBC connection URL:

```text
jdbc:postgresql://localhost:5432/sonarqube
```

| Component | Meaning |
|---|---|
| jdbc:postgresql | PostgreSQL JDBC connection |
| localhost | Database runs on the same EC2 instance |
| 5432 | Default PostgreSQL port |
| sonarqube | Database name |

**Why?**

SonarQube requires database connection information to communicate with PostgreSQL and store persistent analysis data.

Since PostgreSQL and SonarQube run on the same EC2 instance, there is no requirement to expose PostgreSQL port 5432 publicly.

**Security Note:** Never commit actual database passwords to GitHub.

## 80. Configure SonarQube as a Systemd Service

Instead of manually starting SonarQube every time, configure it as a Linux system service.

Create the service file:

```bash
sudo vim /etc/systemd/system/sonar.service
```

Add:

```ini
[Unit]
Description=SonarQube service
After=network.target postgresql.service
Wants=postgresql.service

[Service]
Type=forking

ExecStart=/opt/sonarqube/bin/linux-x86-64/sonar.sh start
ExecStop=/opt/sonarqube/bin/linux-x86-64/sonar.sh stop

User=sonar
Group=sonar
Restart=on-failure

LimitNOFILE=131072
LimitNPROC=8192

[Install]
WantedBy=multi-user.target
```

### Systemd Configuration Explanation

| Configuration | Purpose |
|---|---|
| Description | Describes the service |
| After | Defines service startup ordering |
| Wants | Requests PostgreSQL startup |
| Type=forking | Supports a process that starts in the background |
| ExecStart | Command to start SonarQube |
| ExecStop | Command to stop SonarQube |
| User | Linux user running SonarQube |
| Group | Linux group running SonarQube |
| Restart | Restarts the service after failure |
| LimitNOFILE | Configures file descriptor limit |
| LimitNPROC | Configures process limit |
| WantedBy | Supports automatic startup during boot |

**Why?**

Systemd allows SonarQube to be managed as a Linux service.

It provides:

- Automatic startup after server reboot.
- Service status monitoring.
- Service restart management.
- Centralized service configuration.
- Resource limit configuration.

## 81. Start and Enable SonarQube Service

Reload systemd configuration:

```bash
sudo systemctl daemon-reload
```

Start SonarQube:

```bash
sudo systemctl start sonar
```

Enable automatic startup:

```bash
sudo systemctl enable sonar
```

Verify service status:

```bash
sudo systemctl status sonar
```

Expected output:

```text
Active: active (running)
```

### Useful Systemctl Commands

| Command | Purpose |
|---|---|
| systemctl start sonar | Starts SonarQube |
| systemctl stop sonar | Stops SonarQube |
| systemctl restart sonar | Restarts SonarQube |
| systemctl enable sonar | Enables automatic startup |
| systemctl disable sonar | Disables automatic startup |
| systemctl status sonar | Displays service status |
| systemctl daemon-reload | Reloads systemd service configuration |

**Why?**

To start SonarQube and ensure it starts automatically whenever the EC2 instance reboots.

## 82. Monitor SonarQube Logs

Monitor the main SonarQube log:

```bash
sudo tail -f /opt/sonarqube/logs/sonar.log
```

Expected startup message:

```text
SonarQube is operational
```

### SonarQube Log Files

| Log File | Purpose |
|---|---|
| sonar.log | Main SonarQube process logs |
| web.log | Web server and database-related logs |
| es.log | Elasticsearch logs |
| ce.log | Compute Engine and analysis processing logs |

Check systemd service logs:

```bash
sudo journalctl -u sonar -n 100
```

Monitor Elasticsearch logs:

```bash
sudo tail -f /opt/sonarqube/logs/es.log
```

Monitor web server logs:

```bash
sudo tail -f /opt/sonarqube/logs/web.log
```

**Why?**

To monitor SonarQube startup, identify errors and troubleshoot server-related issues.

## 83. Access SonarQube Dashboard

Open the browser:

```text
http://<SONARQUBE_PUBLIC_IP>:9000
```

Default login credentials:

| Configuration | Value |
|---|---|
| Username | admin |
| Password | admin |

After the first login:

1. Enter the default password.
2. Configure a new secure password.
3. Confirm the password.
4. Open the SonarQube dashboard.

**Why?**

The SonarQube dashboard provides a centralized interface to manage application projects, view analysis results and configure code quality standards.

**Security Note:** Change the default password immediately. Restrict network access and use HTTPS for production deployments.

## 84. Verify SonarQube Installation

Verify PostgreSQL:

```bash
sudo systemctl status postgresql
```

Verify Java:

```bash
java --version
```

Verify SonarQube:

```bash
sudo systemctl status sonar
```

Verify listening port:

```bash
sudo ss -lntp | grep 9000
```

Verify SonarQube application status:

```bash
curl http://localhost:9000/api/system/status
```

Expected application status:

```json
{
  "status": "UP"
}
```

The actual response may contain additional fields.

Successful verification confirms:

- PostgreSQL is running.
- Java is configured.
- SonarQube service is running.
- SonarQube can connect to PostgreSQL.
- SonarQube is listening on port 9000.
- SonarQube dashboard is accessible.

## 85. SonarQube Troubleshooting

If SonarQube fails to start, verify the following:

| Possible Issue | Verification |
|---|---|
| Java compatibility | java --version |
| PostgreSQL service | systemctl status postgresql |
| SonarQube service | systemctl status sonar |
| Database credentials | sonar.properties |
| File permissions | ls -ld /opt/sonarqube |
| Memory availability | free -h |
| Disk space | df -h |
| Kernel memory mapping limit | sysctl vm.max_map_count |
| Port availability | ss -lntp |
| Security Group | AWS EC2 inbound rules |

Check SonarQube logs:

```bash
sudo tail -n 100 /opt/sonarqube/logs/sonar.log
```

Check systemd logs:

```bash
sudo journalctl -u sonar -n 100
```

**Why?**

To identify the root cause of startup failures instead of repeatedly restarting the service without investigating the issue.

## 86. Quality Gate in SonarQube

A Quality Gate is a set of conditions that determines whether application code meets the required quality standards.

Example conditions:

- No unacceptable new security vulnerabilities.
- No unacceptable new reliability issues.
- Required test coverage.
- Acceptable code duplication percentage.

```text
SonarQube Analysis
         ↓
     Quality Gate
         ↓
   ┌─────┴─────┐
   ↓           ↓
  PASS        FAIL
   ↓           ↓
Continue     Stop CI
Pipeline     Pipeline
```

**Why?**

To prevent application code that fails the required quality standards from progressing to Docker image creation and deployment.

Jenkins must be configured to check and enforce the Quality Gate result.

Quality Gate enforcement will be implemented during Jenkins–SonarQube integration.

## 87. Current Project Infrastructure

The project infrastructure now consists of three separate EC2 instances.

| EC2 Instance | Installed Components | Responsibility |
|---|---|---|
| Jenkins Master | Java, Jenkins | Pipeline management |
| Jenkins Agent | Java, Docker, Jenkins-managed Maven and JDK | Build and pipeline execution |
| SonarQube Server | Java 17, PostgreSQL, SonarQube | Code quality analysis |

### Infrastructure Architecture

```text
                GitHub
                   |
                   ↓
           Jenkins Master
             (AWS EC2)
                   |
                   | SSH - Port 22
                   ↓
           Jenkins Agent
             (AWS EC2)
                   |
                   | Maven Build
                   | Application Testing
                   |
                   | Planned Integration
                   ↓ Port 9000
           SonarQube Server
             (AWS EC2)
                   |
                   | JDBC - Port 5432
                   ↓
              PostgreSQL
```

The Jenkins–SonarQube connection represents the upcoming integration stage.

## 88. SonarQube vs Maven vs Trivy

| Maven | SonarQube | Trivy |
|---|---|---|
| Build automation tool | Static code analysis tool | Security scanning tool |
| Compiles source code | Identifies bugs and code smells | Identifies known vulnerabilities |
| Executes unit tests | Analyzes code quality | Scans container images |
| Generates JAR or WAR | Evaluates Quality Gate | Evaluates vulnerability severity |

```text
Maven
  → Build and test application

SonarQube
  → Analyze application code quality

Trivy
  → Scan container image for vulnerabilities
```

These tools serve different purposes in the CI/CD pipeline.

## 89. Interview Explanation — SonarQube Server Setup

After completing and verifying the practical implementation:
I configured a separate Ubuntu EC2 instance on AWS to host the SonarQube server.
I selected a t3.medium instance because SonarQube uses Elasticsearch internally and requires sufficient memory and CPU resources.
I installed PostgreSQL and created a dedicated database and database user to store SonarQube's persistent application data and analysis results.
I installed Java 17 and configured the required Linux kernel parameters, file descriptor limits and process limits for SonarQube and Elasticsearch.
After downloading and installing SonarQube, I created a dedicated non-root Linux user and configured the database connection inside the sonar.properties file.
I configured SonarQube as a systemd service to manage automatic startup, service execution and monitoring.
Finally, I started the SonarQube service, verified the logs and accessed the SonarQube dashboard using port 9000.
The purpose of SonarQube in this project is to perform static code analysis and identify bugs, code smells, security vulnerabilities and maintainability issues before proceeding with containerization and deployment.





Below is the continuation of your existing GitHub documentation, starting from **Section 90**, since your previous note ends at Section 89.

# **PART 6 — Jenkins and SonarQube Integration**

## **90. Introduction to Jenkins–SonarQube Integration**

After setting up the SonarQube server on a separate AWS EC2 instance, the next step is to integrate SonarQube with the existing Jenkins CI pipeline.

Previously, our Jenkins pipeline contained four stages:

- Cleanup Workspace
- Checkout from SCM
- Build Application
- Test Application

Now, we will introduce two additional stages:

- SonarQube Analysis
- Quality Gate

**Why?**

To automate source code quality analysis and evaluate whether the application meets the required quality standards before proceeding with Docker image creation and deployment.

### **Updated CI Pipeline**

```
GitHub Application Repository
            ↓
      Jenkins CI Pipeline
            ↓
      Cleanup Workspace
            ↓
      Source Code Checkout
            ↓
        Maven Build
            ↓
      Application Testing
            ↓
      SonarQube Analysis
            ↓
        Quality Gate
            ↓
      Next CI/CD Stages
```

## **91. Generate SonarQube Authentication Token**

Jenkins requires authentication to communicate with the SonarQube server.

Navigate:

```
SonarQube Dashboard
    → My Account
    → Security
    → Generate Tokens
```

Configure:

| Configuration | Value                      |
| ------------- | -------------------------- |
| Token Name    | Jenkins SonarQube Token    |
| Token Type    | Global Analysis Token      |
| Expiration    | Required expiration period |

Click Generate and copy the generated token securely.

**Why?**

An authentication token allows Jenkins to communicate with SonarQube without directly using the SonarQube account password.

**Security Note:** Never commit the actual token to GitHub. For production environments, prefer a project-specific analysis token with an appropriate expiration period.

## **92. Configure SonarQube Credentials in Jenkins**

Navigate:

```
Manage Jenkins
    → Credentials
    → System
    → Global Credentials
    → Add Credentials
```

Configure:

| Configuration | Value                     |
| ------------- | ------------------------- |
| Kind          | Secret text               |
| Secret        | Generated SonarQube token |
| ID            | jenkins-sonarqube-token   |
| Description   | Jenkins SonarQube Token   |

Click Create.

**Why?**

Jenkins Credentials securely stores the SonarQube authentication token without hardcoding sensitive information inside the Jenkinsfile.

### **GitHub Credentials vs SonarQube Credentials**

| GitHub Credentials           | SonarQube Credentials                  |
| ---------------------------- | -------------------------------------- |
| Username with password       | Secret text                            |
| GitHub Personal Access Token | SonarQube Analysis Token               |
| Credential ID: github        | Credential ID: jenkins-sonarqube-token |
| Accesses GitHub repository   | Authenticates with SonarQube           |

## **93. Install SonarQube Plugins in Jenkins**

Navigate:

```
Manage Jenkins
    → Plugins
    → Available Plugins
```

Search for SonarQube and install the plugins mentioned in the lecture.

| Plugin              | Purpose                                                      |
| ------------------- | ------------------------------------------------------------ |
| SonarQube Scanner   | Integrates Jenkins with SonarQube                            |
| Sonar Quality Gates | Additional Quality Gate integration mentioned in the lecture |

Restart Jenkins if required.

**Why?**

The SonarQube Scanner plugin provides Jenkins pipeline integration, SonarQube server configuration and Quality Gate handling.

The standard SonarQube Scanner plugin provides both `withSonarQubeEnv()` and `waitForQualityGate()`. A separate Quality Gates plugin is not required for these pipeline steps.

## **94. Configure AWS Security Groups**

Since Jenkins and SonarQube are running on separate EC2 instances, network communication must be allowed between them.

### **SonarQube Security Group**

| Type       | Port | Source                        |
| ---------- | ---- | ----------------------------- |
| SSH        | 22   | My IP                         |
| Custom TCP | 9000 | My IP                         |
| Custom TCP | 9000 | Jenkins Master Security Group |
| Custom TCP | 9000 | Jenkins Agent Security Group  |

### **Jenkins Master Security Group**

| Type       | Port | Source                   |
| ---------- | ---- | ------------------------ |
| Custom TCP | 8080 | SonarQube Security Group |

Retain the existing Jenkins inbound rules.

**Why?**

- Jenkins Agent requires port 9000 to send analysis results to SonarQube.
- Jenkins Master requires access to the SonarQube API.
- SonarQube requires access to Jenkins port 8080 to send Quality Gate webhook notifications.

```
Jenkins Master ── Port 9000 ──→ SonarQube
Jenkins Agent  ── Port 9000 ──→ SonarQube
SonarQube      ── Port 8080 ──→ Jenkins Master
```

Use private IP addresses when the EC2 instances have private network connectivity.

## **95. Configure SonarQube Server in Jenkins**

Navigate:

```
Manage Jenkins
    → System
    → SonarQube Servers
    → Add SonarQube
```

Configure:

| Configuration               | Value                            |
| --------------------------- | -------------------------------- |
| Name                        | SonarQube server                 |
| Server URL                  | `http://<SONAR_PRIVATE_IP>:9000` |
| Server Authentication Token | jenkins-sonarqube-token          |

Click Apply and Save.

**Why?**

Jenkins needs the SonarQube server URL and authentication credentials to communicate with the SonarQube server during pipeline execution.

### **Why use Private IP?**

Private IP communication allows Jenkins and SonarQube to communicate internally without unnecessarily exposing services to the public internet.

## **96. Configure SonarQube Scanner in Jenkins Tools**

Navigate:

```
Manage Jenkins
    → Tools
    → SonarQube Scanner
    → Add SonarQube Scanner
```

Configure:

| Configuration         | Value             |
| --------------------- | ----------------- |
| Name                  | SonarQube scanner |
| Install Automatically | Enabled           |

Click Apply and Save.

**What is SonarQube Scanner?**

SonarQube Scanner is a tool that analyzes application source code and sends the analysis results to the SonarQube server.

For our Maven-based Java application, we will execute:

```
mvn sonar:sonar
```

**Note:** The Maven SonarQube plugin performs the analysis in our pipeline. Configuring a separate standalone scanner installation follows the lecture but is not mandatory when using `mvn sonar:sonar`.

## **97. SonarQube Server vs SonarQube Scanner**

| SonarQube Server                      | SonarQube Scanner                 |
| ------------------------------------- | --------------------------------- |
| Processes and stores analysis results | Performs source code analysis     |
| Runs on separate AWS EC2              | Executes on Jenkins Agent         |
| Displays code quality dashboard       | Sends analysis results to server  |
| Evaluates Quality Gate                | Collects code quality information |

```
Jenkins Agent
      ↓
SonarQube Scanner
      ↓
Analyze Source Code
      ↓
Send Analysis Results
      ↓
SonarQube Server
      ↓
Code Quality Dashboard
```

## **98. Add SonarQube Analysis Stage to Jenkinsfile**

Open the existing Jenkinsfile inside the Register App GitHub repository.

Add the following stage after the Test Application stage.

```
stage('SonarQube Analysis') {
    steps {
        script {
            withSonarQubeEnv('SonarQube server') {
                sh 'mvn sonar:sonar'
            }
        }
    }
}
```

### **Code Explanation**

| Component        | Purpose                                                      |
| ---------------- | ------------------------------------------------------------ |
| stage            | Defines a new pipeline stage                                 |
| steps            | Contains pipeline execution steps                            |
| script           | Allows scripted pipeline logic                               |
| withSonarQubeEnv | Provides SonarQube connection and authentication information |
| SonarQube server | References the configured Jenkins SonarQube server           |
| mvn sonar:sonar  | Executes Maven-based SonarQube analysis                      |

**Why?**

To automatically analyze application source code during Jenkins CI pipeline execution.

### **What happens internally?**

```
Jenkins Agent
      ↓
Execute mvn sonar:sonar
      ↓
Analyze Java Source Code
      ↓
Send Analysis Report
      ↓
SonarQube Server
      ↓
Process Analysis Results
      ↓
Display Quality Report
```

The Maven command must execute from the directory containing the application's `pom.xml`.

If the Maven project is inside a `RegisterApp` subdirectory, use:

```
stage('SonarQube Analysis') {
    steps {
        dir('RegisterApp') {
            withSonarQubeEnv('SonarQube server') {
                sh 'mvn sonar:sonar'
            }
        }
    }
}
```

## **99. Execute Jenkins Pipeline and Verify SonarQube Analysis**

Commit the updated Jenkinsfile to GitHub.

Navigate:

```
Jenkins Dashboard
    → register-app-ci
    → Build Now
    → Console Output
```

Verify the SonarQube Analysis stage.

Expected stage status:

```
Cleanup Workspace       SUCCESS
Checkout from SCM       SUCCESS
Build Application       SUCCESS
Test Application        SUCCESS
SonarQube Analysis      SUCCESS
```

Now open:

```
SonarQube Dashboard
    → Projects
    → Register App
```

Verify the analysis report.

SonarQube displays information such as:

- Bugs
- Code smells
- Security vulnerabilities
- Code duplication
- Maintainability
- Test coverage, when coverage reports are supplied
- Quality Gate status

**Why?**

To verify that Jenkins can successfully communicate with SonarQube and submit application analysis results.

A successful analysis stage does not necessarily mean that the application has passed the Quality Gate.

## **100. Configure SonarQube Webhook**

A webhook allows SonarQube to automatically notify Jenkins when analysis processing is completed.

Navigate:

```
SonarQube Dashboard
    → Administration
    → Configuration
    → Webhooks
    → Create
```

Configure:

| Configuration | Value                                                        |
| ------------- | ------------------------------------------------------------ |
| Name          | SonarQube webhook                                            |
| URL           | `http://<JENKINS_MASTER_PRIVATE_IP>:8080/sonarqube-webhook/` |

Click Create.

### **Webhook URL**

```
http://<JENKINS_MASTER_PRIVATE_IP>:8080/sonarqube-webhook/
```

The trailing slash is important.

**Why?**

SonarQube processes analysis results asynchronously. Jenkins needs to receive a notification when the Quality Gate result becomes available.

Without a properly configured webhook, Jenkins may wait for the Quality Gate result until a timeout occurs.

### **Webhook Workflow**

```
Jenkins Agent
      ↓
Submit SonarQube Analysis
      ↓
SonarQube Server
      ↓
Process Analysis Results
      ↓
Evaluate Quality Gate
      ↓
Send Webhook Notification
      ↓
Jenkins Master
      ↓
Continue or Stop Pipeline
```

## **101. What is a Quality Gate?**

A Quality Gate is a collection of conditions used to determine whether application code satisfies the required quality standards.

Example conditions:

| Condition        | Purpose                       |
| ---------------- | ----------------------------- |
| Bugs             | Identify reliability issues   |
| Vulnerabilities  | Identify security issues      |
| Code Coverage    | Evaluate test coverage        |
| Code Duplication | Identify repeated code        |
| Maintainability  | Evaluate code maintainability |

The actual conditions depend on the configured Quality Gate.

**Why?**

To prevent application code that does not meet the required quality standards from progressing through the CI/CD pipeline when enforcement is enabled.

## **102. Add Quality Gate Stage to Jenkinsfile**

Add the Quality Gate stage after SonarQube Analysis.

### **Lecture Implementation**

```
stage('Quality Gate') {
    steps {
        script {
            waitForQualityGate abortPipeline: false,
                credentialsId: 'jenkins-sonarqube-token'
        }
    }
}
```

### **Code Explanation**

| Component            | Purpose                                                               |
| -------------------- | --------------------------------------------------------------------- |
| waitForQualityGate   | Waits for the SonarQube Quality Gate result                           |
| abortPipeline: false | Does not automatically abort the pipeline when the Quality Gate fails |
| credentialsId        | References the SonarQube authentication credential                    |

**Why?**

To allow Jenkins to receive and evaluate the Quality Gate result after SonarQube completes its analysis.

## **103. Quality Gate — abortPipeline True vs False**

| abortPipeline: false                          | abortPipeline: true                       |
| --------------------------------------------- | ----------------------------------------- |
| Does not automatically abort the pipeline     | Aborts the pipeline when the gate fails   |
| Subsequent stages may continue                | Prevents subsequent stages from executing |
| Suitable for initial learning and observation | Suitable for enforcing code quality       |

### **Production-Oriented Implementation**

```
stage('Quality Gate') {
    steps {
        timeout(time: 10, unit: 'MINUTES') {
            waitForQualityGate abortPipeline: true
        }
    }
}
```

**Why use timeout?**

To prevent Jenkins from waiting indefinitely if the SonarQube webhook or server communication fails.

### **Quality Gate Enforcement Workflow**

```
      SonarQube Analysis
              ↓
         Quality Gate
              ↓
       ┌──────┴──────┐
       ↓             ↓
      PASS          FAIL
       ↓             ↓
 Continue CI      Stop CI
       ↓
 Docker Build
```

This workflow applies when Quality Gate enforcement is enabled using `abortPipeline: true`.


```

### **Jenkins Pipeline Stages**

| Stage              | Purpose                                       |
| ------------------ | --------------------------------------------- |
| Cleanup Workspace  | Removes previous build files                  |
| Checkout from SCM  | Pulls source code from GitHub                 |
| Build Application  | Compiles and packages the application         |
| Test Application   | Executes unit tests                           |
| SonarQube Analysis | Analyzes source code quality                  |
| Quality Gate       | Evaluates and enforces code quality standards |

Replace the example GitHub repository URL with the actual repository URL.

## **105. Execute and Verify Complete CI Pipeline**

Navigate:

```
Jenkins Dashboard
    → register-app-ci
    → Build Now
    → Console Output
```

Expected output when all stages pass:

```
Cleanup Workspace       SUCCESS
Checkout from SCM       SUCCESS
Build Application       SUCCESS
Test Application        SUCCESS
SonarQube Analysis      SUCCESS
Quality Gate            SUCCESS

Finished: SUCCESS
```

Open the SonarQube dashboard and verify the project analysis report and Quality Gate status.

**Why?**

To verify that application building, testing, static code analysis and Quality Gate validation are working together.

## **106. Jenkins Master vs Jenkins Agent vs SonarQube Server**

| Activity                           | Where it happens |
| ---------------------------------- | ---------------- |
| Install Jenkins plugins            | Jenkins Master   |
| Store SonarQube credentials        | Jenkins Master   |
| Configure SonarQube server         | Jenkins Master   |
| Configure scanner tools            | Jenkins Master   |
| Checkout source code               | Jenkins Agent    |
| Maven build                        | Jenkins Agent    |
| Application testing                | Jenkins Agent    |
| Execute `mvn sonar:sonar`          | Jenkins Agent    |
| Process and store analysis results | SonarQube Server |
| Evaluate Quality Gate              | SonarQube Server |
| Send webhook notification          | SonarQube Server |
| Receive webhook notification       | Jenkins Master   |

## **107. Complete Jenkins–SonarQube Architecture**

```
           GitHub Repository
                  ↓
           Jenkins Master
              (AWS EC2)
                  ↓
           Jenkins Agent
              (AWS EC2)
                  ↓
          Cleanup Workspace
                  ↓
          Checkout Source Code
                  ↓
             Maven Build
                  ↓
          Application Testing
                  ↓
           mvn sonar:sonar
                  ↓
              Port 9000
                  ↓
           SonarQube Server
              (AWS EC2)
                  ↓
          Process Analysis
                  ↓
            Quality Gate
                  ↓
         Webhook Notification
                  ↓
              Port 8080
                  ↓
           Jenkins Master
                  ↓
         Continue or Stop CI
```

## **108. SonarQube Analysis vs Quality Gate**

| SonarQube Analysis               | Quality Gate                                         |
| -------------------------------- | ---------------------------------------------------- |
| Analyzes application source code | Evaluates analysis results                           |
| Identifies bugs and code smells  | Checks configured quality conditions                 |
| Generates code quality reports   | Provides Pass or Fail status                         |
| Executes using `mvn sonar:sonar` | Checks using `waitForQualityGate`                    |
| Identifies code quality issues   | Controls subsequent pipeline execution when enforced |

```
SonarQube Analysis
    → Analyze source code and generate report

Quality Gate
    → Evaluate report against quality standards
```

## **109. GitHub Webhook vs SonarQube Webhook**

| GitHub Webhook                        | SonarQube Webhook                        |
| ------------------------------------- | ---------------------------------------- |
| Sends notification from GitHub        | Sends notification from SonarQube        |
| Triggered by configured GitHub events | Triggered after analysis processing      |
| Can automatically trigger Jenkins CI  | Notifies Jenkins of Quality Gate results |
| GitHub → Jenkins                      | SonarQube → Jenkins                      |

GitHub webhook configuration is still pending in our project.

## **110. Jenkins–SonarQube Troubleshooting**

| Possible Issue           | Verification                                      |
| ------------------------ | ------------------------------------------------- |
| Authentication failure   | Verify SonarQube token                            |
| Connection failure       | Verify server URL and port 9000                   |
| Scanner failure          | Verify Maven and Java compatibility               |
| Project not appearing    | Verify analysis logs and project configuration    |
| Quality Gate timeout     | Verify webhook configuration                      |
| Webhook delivery failure | Verify Jenkins port 8080 and network connectivity |
| Quality Gate failure     | Check SonarQube analysis report                   |
| Maven execution failure  | Verify the directory containing `pom.xml`         |

**Why?**

To identify and resolve integration issues between Jenkins and SonarQube.



## **111. Interview Explanation — Jenkins and SonarQube Integration**

After completing and verifying the practical implementation:
I integrated SonarQube with Jenkins to automate static code analysis and code quality validation as part of the CI pipeline.
First, I generated a SonarQube authentication token and securely stored it inside Jenkins Credentials as Secret Text.
I installed the SonarQube Scanner plugin and configured the SonarQube server URL and authentication credentials in Jenkins.
After that, I configured the scanner and added a SonarQube Analysis stage inside the existing Jenkinsfile using the `withSonarQubeEnv()` block and `mvn sonar:sonar` command.
The analysis executes on the Jenkins Agent, and the results are sent to the SonarQube server running on a separate AWS EC2 instance.
I also configured a SonarQube webhook to notify the Jenkins Master when analysis processing is completed.
Finally, I implemented a Quality Gate stage using `waitForQualityGate` to evaluate the code quality result. With Quality Gate enforcement enabled, the pipeline stops if the application fails to meet the required quality standards.
This ensures that only applications satisfying the configured code quality requirements proceed to subsequent containerization and deployment stages.




Below is the continuation of your existing GitHub documentation, starting from **Section 112**, since your previous note ends at Section 111.

# **PART 7 — Docker, Docker Hub and Trivy Integration with Jenkins**

## **112. Introduction to Docker Integration with Jenkins**

After integrating SonarQube and Quality Gate into the Jenkins CI pipeline, the next step is to package the application into a Docker image, publish it to Docker Hub and perform security scanning.

Previously, our Jenkins pipeline contained:

- Cleanup Workspace
- Checkout from SCM
- Build Application
- Test Application
- SonarQube Analysis
- Quality Gate

Now, we will introduce three additional stages:

- Build & Push Docker Image
- Trivy Scan
- Cleanup Artifacts

### **Updated CI Pipeline Workflow**

```
GitHub Application Repository
            ↓
      Jenkins CI Pipeline
            ↓
      Source Code Checkout
            ↓
        Maven Build
            ↓
      Application Testing
            ↓
      SonarQube Analysis
            ↓
        Quality Gate
            ↓
      Docker Image Build
            ↓
        Docker Hub
            ↓
        Trivy Scan
            ↓
      Cleanup Artifacts
```

## **113. Why Integrate Docker with Jenkins?**

Docker packages the application and its required dependencies into a container image.

For our RegisterApp Java application, the image contains:

- Java runtime
- Application JAR file
- Required runtime dependencies
- Required application configuration

**Why?**

Instead of manually installing and configuring the application on every server, we can deploy the same Docker image across different environments.

Jenkins automates the Docker image creation and publishing process.

## **114. What is Docker Hub?**

Docker Hub is a cloud-based container image registry used to store, share and retrieve Docker images.

Example:

```
docker pull myuser/user-registration-service:1.0.0-1
```

The image stored in Docker Hub can later be pulled by Kubernetes for application deployment.

**Why?**

To provide a centralized location for storing versioned application images generated by the Jenkins CI pipeline.

## **115. Install Docker Plugins in Jenkins**

Navigate:

```
Manage Jenkins
    → Plugins
    → Available Plugins
```

Search for Docker.

The lecture mentions the following plugins:

| Plugin                             | Purpose                                             |
| ---------------------------------- | --------------------------------------------------- |
| Docker Commons                     | Provides shared Docker-related functionality        |
| Docker Pipeline                    | Supports Docker operations inside Jenkins pipelines |
| Docker API                         | Provides Docker API integration                     |
| Docker Build Step                  | Supports Docker build operations                    |
| CloudBees Docker Build and Publish | Supports Docker image building and publishing       |

Install the required plugins and restart Jenkins if necessary.

**Why?**

Docker Pipeline integration allows Jenkins to perform Docker operations directly from the Jenkinsfile.

For example:

```
docker.build('my-app')
```

**Note:** Docker Pipeline and its required dependencies are sufficient for the pipeline code used in this project. The other plugins are mentioned in the lecture but are not necessarily required.

## **116. Verify Docker Installation on Jenkins Agent**

During the Jenkins Master–Agent setup, we installed Docker on the Jenkins Agent.

Connect to the Jenkins Agent and verify:

```
docker --version
```

Check whether Docker is running:

```
sudo systemctl status docker
```

Verify Docker daemon access:

```
docker ps
```

### **Jenkins Agent Requirements**

| Requirement          | Purpose                                      |
| -------------------- | -------------------------------------------- |
| Docker Engine        | Builds and manages Docker images             |
| Docker CLI           | Executes Docker commands                     |
| Docker permissions   | Allows Jenkins Agent to access Docker daemon |
| Network connectivity | Allows images to be pushed to Docker Hub     |
| Dockerfile           | Defines how the application image is built   |

**Why?**

The Docker build and push operations execute on the Jenkins Agent, not on the Jenkins Master.

Installing Docker plugins in Jenkins does not automatically install Docker Engine on the Agent.

## **117. Generate Docker Hub Access Token**

Open Docker Hub and log in to your account.

Navigate:

```
Docker Hub
    → Account Settings
    → Personal Access Tokens
    → Generate New Token
```

Configure:

| Configuration     | Value                      |
| ----------------- | -------------------------- |
| Token Description | Jenkins Docker Hub         |
| Permissions       | Read & Write               |
| Expiration        | Required expiration period |

Generate the token and store it securely.

**Why?**

An access token allows Jenkins to authenticate with Docker Hub without using the actual Docker Hub account password.

**Security Note:** Never commit the Docker Hub access token to GitHub.

## **118. Configure Docker Hub Credentials in Jenkins**

Navigate:

```
Manage Jenkins
    → Credentials
    → System
    → Global Credentials
    → Add Credentials
```

Configure:

| Configuration | Value                   |
| ------------- | ----------------------- |
| Kind          | Username with password  |
| Username      | Docker Hub username     |
| Password      | Docker Hub access token |
| ID            | dockerhub               |
| Description   | Docker Hub Credentials  |

Click Create.

The Jenkinsfile references these credentials using:

```
docker.withRegistry('', 'dockerhub')
```

**Why?**

Jenkins requires authentication to push Docker images to the Docker Hub repository.

Storing credentials inside Jenkins avoids hardcoding sensitive information inside the Jenkinsfile.

## **119. GitHub vs SonarQube vs Docker Hub Credentials**

| GitHub                 | SonarQube                   | Docker Hub              |
| ---------------------- | --------------------------- | ----------------------- |
| Username with password | Secret text                 | Username with password  |
| GitHub PAT             | SonarQube token             | Docker Hub access token |
| ID: github             | ID: jenkins-sonarqube-token | ID: dockerhub           |
| Access source code     | Authenticate code analysis  | Push Docker images      |

All three credentials are securely managed inside Jenkins Credentials.

## **120. Configure Environment Variables in Jenkinsfile**

Add an environment block inside the existing Jenkinsfile.

```
environment {
    APP_NAME = "user-registration-service"
    RELEASE = "1.0.0"
    DOCKER_USER = "YOUR_DOCKERHUB_USERNAME"
    DOCKER_PASS = "dockerhub"
    IMAGE_NAME = "${DOCKER_USER}/${APP_NAME}"
    IMAGE_TAG = "${RELEASE}-${BUILD_NUMBER}"
}
```

### **Environment Variable Explanation**

| Variable     | Purpose                                           |
| ------------ | ------------------------------------------------- |
| APP_NAME     | Defines application image name                    |
| RELEASE      | Defines application release version               |
| DOCKER_USER  | Specifies Docker Hub username                     |
| DOCKER_PASS  | References Jenkins credential ID                  |
| IMAGE_NAME   | Defines complete Docker image name                |
| IMAGE_TAG    | Combines release version and Jenkins build number |
| BUILD_NUMBER | Automatically provided by Jenkins                 |

**Why?**

Environment variables allow us to reuse common configuration values across multiple Jenkins pipeline stages instead of repeatedly hardcoding them.

**Note:** `DOCKER_PASS` contains the Jenkins credential ID, not the actual Docker Hub password.

The lecture also includes `JENKINS_API_TOKEN`, which is not required for the Docker integration shown here.

## **121. Docker Image Naming and Tagging**

The complete Docker image name is generated using:

```
IMAGE_NAME = "${DOCKER_USER}/${APP_NAME}"
```

Example:

```
myuser/user-registration-service
```

The image tag is generated using:

```
IMAGE_TAG = "${RELEASE}-${BUILD_NUMBER}"
```

Suppose the application release is `1.0.0`.

| Jenkins Build Number | Docker Image Tag |
| -------------------- | ---------------- |
| 1                    | 1.0.0-1          |
| 2                    | 1.0.0-2          |
| 3                    | 1.0.0-3          |
| 4                    | 1.0.0-4          |
| 5                    | 1.0.0-5          |

Complete image name:

```
myuser/user-registration-service:1.0.0-5
```

**Why?**

Version-specific image tags help identify application builds, track deployments and roll back to previous versions when required.

## **122. Version-Specific Tag vs Latest Tag**

| Version-Specific Tag                      | Latest Tag                            |
| ----------------------------------------- | ------------------------------------- |
| Identifies a particular application build | Conventional tag pointing to an image |
| Example: 1.0.0-5                          | Example: latest                       |
| Helps track application versions          | Can be updated with subsequent builds |
| Preferred for Kubernetes deployment       | Convenient for testing                |
| Supports controlled rollback              | Does not clearly identify a build     |

Example:

```
myuser/user-registration-service:1.0.0-5

myuser/user-registration-service:latest
```

Both tags can reference the same Docker image.

For our upcoming GitOps deployment, we will use the version-specific tag.

## **123. Prepare Dockerfile in Application Repository**

Before building the Docker image, verify that the application repository contains a Dockerfile.

Expected repository structure:

```
Register-App/
├── src/
├── pom.xml
├── Dockerfile
├── Jenkinsfile
└── target/
    └── register-app.jar
```

The `target` directory is generated during the Maven build.

**What is a Dockerfile?**

A Dockerfile is a text file containing instructions for building a Docker image.

Example Dockerfile for a Java application:

```
FROM eclipse-temurin:17-jre

WORKDIR /app

COPY target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
```

| Instruction | Purpose                                   |
| ----------- | ----------------------------------------- |
| FROM        | Specifies the base image                  |
| WORKDIR     | Defines the working directory             |
| COPY        | Copies the application JAR into the image |
| EXPOSE      | Documents the application port            |
| ENTRYPOINT  | Defines the application startup command   |

**Why?**

To package the Java application and its runtime environment into a deployable Docker image.

This is an example Dockerfile. Retain your existing Dockerfile if your RegisterApp repository already contains one. Verify the actual JAR name and application port.

## **124. Add Build & Push Docker Image Stage**

Open the existing Jenkinsfile and add the following stage after Quality Gate.

```
stage('Build & Push Docker Image') {
    steps {
        script {
            docker.withRegistry('', DOCKER_PASS) {

                def docker_image = docker.build("${IMAGE_NAME}")

                docker_image.push("${IMAGE_TAG}")

                docker_image.push('latest')
            }
        }
    }
}
```

### **Code Explanation**

| Component             | Purpose                                   |
| --------------------- | ----------------------------------------- |
| stage                 | Defines a new pipeline stage              |
| script                | Allows scripted pipeline logic            |
| docker.withRegistry() | Configures Docker registry authentication |
| DOCKER_PASS           | References Jenkins credential ID          |
| docker.build()        | Builds the image using Dockerfile         |
| docker_image.push()   | Pushes the image to Docker Hub            |
| IMAGE_TAG             | Specifies the version-specific image tag  |
| latest                | Publishes the image with the latest tag   |

### **What happens internally?**

```
Jenkins Agent
      ↓
Read Dockerfile
      ↓
Build Docker Image
      ↓
Authenticate with Docker Hub
      ↓
Push Version-Specific Image
      ↓
Push Latest Image
      ↓
Docker Hub Repository
```

**Why?**

To automate Docker image creation and publishing whenever the Jenkins CI pipeline executes successfully up to this stage.

## **125. Execute Pipeline and Verify Docker Hub Image**

Commit the updated Jenkinsfile to GitHub.

Navigate:

```
Jenkins Dashboard
    → register-app-ci
    → Build Now
    → Console Output
```

Verify that the Build & Push Docker Image stage completes successfully.

Now navigate:

```
Docker Hub
    → My Repositories
    → user-registration-service
    → Tags
```

Expected image tags:

```
myuser/user-registration-service:1.0.0-1

myuser/user-registration-service:latest
```

**Successful execution confirms:**

- Jenkins Agent can access Docker Engine.
- Dockerfile can build the application image.
- Docker Hub credentials are valid.
- Jenkins can publish Docker images.
- Version-specific image tags are generated successfully.

## **126. Introduction to Trivy**

Trivy is a security scanning tool used to identify known vulnerabilities in container images, application dependencies and operating system packages.

A Docker image may contain:

- Application dependencies
- Java runtime
- Operating system packages
- Third-party libraries

These components may contain known security vulnerabilities.

**Why?**

To identify vulnerable components inside the Docker image before deploying the application to Kubernetes.

## **127. Install and Verify Trivy on Jenkins Agent**

Since our pipeline executes on Jenkins Agent, Trivy must be installed on the Agent or made available through a supported execution method.

Connect to the Jenkins Agent.

Install Trivy using the official installation instructions:

[https://trivy.dev/latest/getting-started/installation/](https://trivy.dev/latest/getting-started/installation/?utm_source=chatgpt.com)

Verify installation:

```
trivy --version
```

**Why install Trivy on Jenkins Agent?**

The Jenkins Agent executes the Docker build and security scanning stages. Therefore, the Trivy command must be available in the Agent's execution environment.

## **128. Scan Docker Image Using Trivy**

Basic image scanning command:

```
trivy image myuser/user-registration-service:latest
```

To scan only High and Critical vulnerabilities:

```
trivy image --severity HIGH,CRITICAL myuser/user-registration-service:latest
```

To fail the command when High or Critical vulnerabilities are detected:

```
trivy image --severity HIGH,CRITICAL --exit-code 1 myuser/user-registration-service:latest
```

### **Command Explanation**

| Parameter     | Purpose                                                             |
| ------------- | ------------------------------------------------------------------- |
| trivy image   | Scans a container image                                             |
| --severity    | Filters vulnerabilities by severity                                 |
| HIGH,CRITICAL | Selects High and Critical vulnerabilities                           |
| --exit-code 1 | Returns a failure status when matching vulnerabilities are detected |

### **Vulnerability Severity Levels**

| Severity | Meaning                          |
| -------- | -------------------------------- |
| UNKNOWN  | Severity has not been determined |
| LOW      | Lower severity vulnerability     |
| MEDIUM   | Moderate severity vulnerability  |
| HIGH     | High severity vulnerability      |
| CRITICAL | Critical severity vulnerability  |

## **129. Add Trivy Scan Stage to Jenkinsfile**

Add the following stage after Build & Push Docker Image.

```
stage('Trivy Scan') {
    steps {
        script {
            docker.withRegistry('', DOCKER_PASS) {
                sh 'trivy image --severity HIGH,CRITICAL --exit-code 1 "$IMAGE_NAME:$IMAGE_TAG"'
            }
        }
    }
}
```

### **Code Explanation**

| Component                | Purpose                                                    |
| ------------------------ | ---------------------------------------------------------- |
| Trivy Scan               | Defines the security scanning stage                        |
| docker.withRegistry()    | Provides registry authentication                           |
| IMAGE_NAME               | Specifies the Docker image name                            |
| IMAGE_TAG                | Specifies the current build version                        |
| --severity HIGH,CRITICAL | Checks High and Critical vulnerabilities                   |
| --exit-code 1            | Fails the stage when matching vulnerabilities are detected |

**Why use IMAGE_TAG instead of latest?**

To scan the exact Docker image version generated by the current Jenkins build.

### **Trivy Security Workflow**

```
Docker Image Build
        ↓
Push Image to Docker Hub
        ↓
Trivy Security Scan
        ↓
Check Vulnerabilities
        ↓
  ┌─────┴─────┐
  ↓           ↓
 PASS        FAIL
  ↓           ↓
Continue    Stop CI
Pipeline    Pipeline
```

**Important:** Our lecture follows the Build → Push → Scan approach. For a production-oriented pipeline, scanning before pushing is preferable to prevent vulnerable images from being published.

## **130. SonarQube Quality Gate vs Trivy Security Scan**

| SonarQube Quality Gate               | Trivy Security Scan                          |
| ------------------------------------ | -------------------------------------------- |
| Evaluates source code quality        | Evaluates container image vulnerabilities    |
| Executes before Docker build         | Executes after Docker build                  |
| Checks configured quality conditions | Checks known security vulnerabilities        |
| Uses `waitForQualityGate`            | Uses `trivy image`                           |
| Can stop pipeline on quality failure | Can stop pipeline on vulnerability detection |

```
SonarQube
    → Is the application code meeting quality standards?

Trivy
    → Does the container image contain known vulnerabilities?
```

Both tools contribute to implementing a DevSecOps pipeline.

## **131. Add Cleanup Artifacts Stage**

During pipeline execution, Jenkins Agent generates temporary files and build artifacts.

These may include:

- Application source code
- Compiled Java classes
- Maven target directory
- Application JAR files
- Temporary build files

Add the following stage:

```
stage('Cleanup Artifacts') {
    steps {
        cleanWs()
    }
}
```

**Why?**

To remove temporary workspace files and reduce unnecessary disk usage on the Jenkins Agent.

### **Cleanup Workspace vs Cleanup Docker Image**

| Workspace Cleanup                       | Docker Image Cleanup                    |
| --------------------------------------- | --------------------------------------- |
| Removes Jenkins workspace files         | Removes local Docker images             |
| Uses `cleanWs()`                        | Uses `docker image rm`                  |
| Removes source code and build artifacts | Removes images from local Docker Engine |
| Does not remove Docker Hub images       | Does not remove Docker Hub images       |

### **Alternative: Cleanup Using Post Block**

```
post {
    always {
        cleanWs()
    }
}
```

**Why use&#x20;**`always`**?**

To execute workspace cleanup regardless of whether the pipeline succeeds or fails.

This is preferable to a normal cleanup stage, which may be skipped when an earlier stage fails.



## **133. Complete Jenkins CI Pipeline Stages**

| Stage                     | Purpose                                |
| ------------------------- | -------------------------------------- |
| Cleanup Workspace         | Removes previous build files           |
| Checkout from SCM         | Pulls application source code          |
| Build Application         | Compiles and packages Java application |
| Test Application          | Executes unit tests                    |
| SonarQube Analysis        | Performs static code analysis          |
| Quality Gate              | Enforces code quality standards        |
| Build & Push Docker Image | Creates and publishes Docker image     |
| Trivy Scan                | Scans Docker image vulnerabilities     |
| Post Cleanup              | Removes temporary workspace files      |

## **134. Execute and Verify Complete CI Pipeline**

Navigate:

```
Jenkins Dashboard
    → register-app-ci
    → Build Now
    → Console Output
```

Expected output when all checks pass:

```
Cleanup Workspace          SUCCESS
Checkout from SCM          SUCCESS
Build Application          SUCCESS
Test Application           SUCCESS
SonarQube Analysis         SUCCESS
Quality Gate               SUCCESS
Build & Push Docker Image  SUCCESS
Trivy Scan                 SUCCESS
Post Cleanup               SUCCESS

Finished: SUCCESS
```

Verify the generated image in Docker Hub and review the Trivy vulnerability report in Jenkins Console Output.

## **135. Jenkins Master vs Jenkins Agent vs External Services**

| Activity                         | Where it happens |
| -------------------------------- | ---------------- |
| Install Jenkins Docker plugins   | Jenkins Master   |
| Configure Docker Hub credentials | Jenkins Master   |
| Configure pipeline job           | Jenkins Master   |
| Checkout source code             | Jenkins Agent    |
| Maven build and testing          | Jenkins Agent    |
| Execute SonarQube Scanner        | Jenkins Agent    |
| Process SonarQube analysis       | SonarQube Server |
| Evaluate Quality Gate            | SonarQube Server |
| Build Docker image               | Jenkins Agent    |
| Push Docker image                | Jenkins Agent    |
| Store Docker image               | Docker Hub       |
| Execute Trivy scan               | Jenkins Agent    |
| Cleanup workspace                | Jenkins Agent    |

## **136. Complete CI Pipeline Architecture**

```
              Developer
                  ↓
          GitHub Repository
                  ↓
           Jenkins Master
              (AWS EC2)
                  ↓
           Jenkins Agent
              (AWS EC2)
                  ↓
          Cleanup Workspace
                  ↓
          Checkout Source Code
                  ↓
             Maven Build
                  ↓
          Application Testing
                  ↓
          SonarQube Analysis
                  ↓
             Quality Gate
                  ↓
           Docker Image Build
                  ↓
              Docker Hub
                  ↓
          Trivy Security Scan
                  ↓
           Cleanup Workspace
                  ↓
           CI Build Status
                  ↓
        Upcoming CD Pipeline
```

## **137. Docker and Trivy Troubleshooting**

| Possible Issue                    | Verification                                       |
| --------------------------------- | -------------------------------------------------- |
| Docker command not found          | `docker --version`                                 |
| Docker daemon not running         | `sudo systemctl status docker`                     |
| Docker permission denied          | Verify Agent user's Docker permissions             |
| Docker Hub authentication failure | Verify Docker Hub credentials                      |
| Dockerfile not found              | Verify repository and build directory              |
| Application JAR not found         | Verify Maven target directory                      |
| Docker image push failure         | Verify repository permissions                      |
| Trivy command not found           | `trivy --version`                                  |
| Trivy image access failure        | Verify image name, tag and authentication          |
| Trivy scan failure                | Review detected vulnerabilities and scanner errors |
| Insufficient disk space           | `df -h`                                            |
| Workspace cleanup failure         | Verify Workspace Cleanup plugin                    |

## **138. Interview Explanation — Docker, Docker Hub and Trivy Integration**

I integrated Docker with Jenkins to automate container image creation and publishing as part of the CI pipeline.
First, I installed the required Docker plugins in Jenkins and verified Docker installation on the Jenkins Agent.
I generated a Docker Hub access token and securely stored it inside Jenkins Credentials using Username with Password authentication.
After that, I configured environment variables inside the Jenkinsfile for the application name, release version, Docker Hub username and image tag.
I implemented the Build & Push Docker Image stage using `docker.build()` and `docker.withRegistry()` to build the application image and push it to Docker Hub with both a version-specific tag and the latest tag.
I used the Jenkins build number along with the release version to generate unique image tags, which helps with version tracking, deployment and rollback.
After publishing the Docker image, I integrated Trivy to scan the generated image for known security vulnerabilities in operating system packages and application dependencies.
I configured Trivy to fail the pipeline if High or Critical vulnerabilities are detected.
Finally, I configured workspace cleanup to remove temporary build files from the Jenkins Agent.
This automated the CI process from source code checkout to application building, testing, code quality validation, containerization, image publishing and security scanning.

