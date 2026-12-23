# Jenkins Declarative Pipeline – Beginner Notes

## 1. What is a Jenkins Pipeline?

A Jenkins Pipeline is a sequence of automated steps used to build, test, and deploy an application.

Instead of manually performing every task, Jenkins executes these steps automatically.

### Example CI/CD Flow

```text
Developer Pushes Code to GitHub
              |
              v
      Jenkins Controller
   (Manages the Pipeline)
              |
              v
       Jenkins Agent
    (Executes the Pipeline)
              |
              v
      Cleanup Workspace
              |
              v
      Checkout from GitHub
              |
              v
       Build Application
              |
              v
        Test Application
              |
              v
       Create Docker Image
              |
              v
       Push to Docker Hub
              |
              v
       Deploy Application
```

**Main Goal:** Automate the process of taking source code from GitHub, building it, testing it, packaging it, and deploying it.

---

## 2. Jenkins Controller and Agent

### Jenkins Controller

The Controller is responsible for managing Jenkins jobs and pipelines.

Responsibilities:
- Manage Jenkins configuration.
- Schedule pipeline execution.
- Assign jobs to Agents.
- Monitor build progress.
- Display build results.

### Jenkins Agent

The Agent is the machine where the actual pipeline commands execute.

Responsibilities:
- Execute pipeline stages.
- Checkout application source code.
- Run Maven builds.
- Execute automated tests.
- Create Docker images.
- Perform deployment tasks when assigned.

**Remember:**

Controller = Manage and Schedule

Agent = Execute and Build

---

## 3. Pipeline Declaration

### Code

```groovy
pipeline {
```

### Explanation

`pipeline { }` is the main block used to define a Jenkins Declarative Pipeline.

It contains the configuration, environment variables, stages, and steps that Jenkins should execute.

### Example

```groovy
pipeline {
    agent any

    stages {
        stage("Build") {
            steps {
                echo "Building Application"
            }
        }
    }
}
```

This pipeline tells Jenkins to execute a stage named Build and print a message.

**Interview Answer:**

"A Jenkins Declarative Pipeline is defined using the pipeline block. It contains stages and steps that automate the software build, test, and deployment process."

---

## 4. Agent Selection

### Code

```groovy
agent { label 'Jenkins-Agent' }
```

### Explanation

This tells Jenkins to execute the pipeline on an Agent that matches the label `Jenkins-Agent`.

The Controller manages the pipeline, but the Agent performs the actual work.

### Example

Suppose we have:

```text
Jenkins Controller EC2
        |
        | Assigns Pipeline
        v
Jenkins Agent EC2
        |
        | Executes Commands
        v
Maven Build and Testing
```

### Why do we use an Agent?

We use Agents to distribute workload and execute build tasks on separate machines instead of running everything on the Controller.

**Interview Answer:**

"The agent directive specifies where the pipeline should execute. In my setup, I use a dedicated Jenkins Agent to execute build and testing tasks while the Controller manages the pipeline."

---

## 5. Tools Configuration

### Code

```groovy
tools {
    jdk 'Java17'
    maven 'Maven3'
}
```

### Explanation

This block specifies which JDK and Maven installations Jenkins should use for the pipeline.

| Configuration | Meaning |
|---|---|
| `jdk 'Java17'` | Use the JDK installation named Java17 |
| `maven 'Maven3'` | Use the Maven installation named Maven3 |

These names must match the tool names configured in:

**Manage Jenkins → Tools**

### Why do we use JDK and Maven?

JDK is required to compile and run Java applications.

Maven is used to manage dependencies, compile source code, run tests, and package applications.

If automatic installation is configured, Jenkins can provision the selected tools on the machine where the pipeline runs.

**Interview Answer:**

"The tools block specifies the JDK and Maven versions required for the pipeline. Jenkins uses these configured tools to compile, test, and package the Java application on the Agent."

---

## 6. Environment Variables

### Code

```groovy
environment {
    APP_NAME = "register-app-pipeline"
    RELEASE = "1.0.0"
    DOCKER_USER = "ashfaque9x"
    DOCKER_PASS = 'dockerhub'
    IMAGE_NAME = "${DOCKER_USER}" + "/" + "${APP_NAME}"
    IMAGE_TAG = "${RELEASE}-${BUILD_NUMBER}"
    JENKINS_API_TOKEN = credentials("JENKINS_API_TOKEN")
}
```

### Explanation

The environment block defines variables that can be reused throughout the pipeline.

Instead of repeatedly typing the same values, we store them in variables.

### Variable Explanation

| Variable | Meaning |
|---|---|
| `APP_NAME` | Application name |
| `RELEASE` | Application release version |
| `DOCKER_USER` | Docker Hub username |
| `DOCKER_PASS` | A variable intended for Docker credentials |
| `IMAGE_NAME` | Docker image repository name |
| `IMAGE_TAG` | Docker image version/tag |
| `JENKINS_API_TOKEN` | Loads a Jenkins credential into an environment variable |

### Example: IMAGE_NAME

```groovy
APP_NAME = "register-app-pipeline"
DOCKER_USER = "ashfaque9x"

IMAGE_NAME = "${DOCKER_USER}" + "/" + "${APP_NAME}"
```

Result:

```text
ashfaque9x/register-app-pipeline
```

Docker Hub image names commonly follow this format:

```text
username/repository-name
```

### Example: IMAGE_TAG

```groovy
RELEASE = "1.0.0"
IMAGE_TAG = "${RELEASE}-${BUILD_NUMBER}"
```

Suppose Jenkins is executing build number 15.

Result:

```text
1.0.0-15
```

Every Jenkins build can receive a different tag, which helps identify different application builds.

### What is BUILD_NUMBER?

`BUILD_NUMBER` is a predefined Jenkins environment variable that identifies the current build's number.

### What is credentials()?

```groovy
JENKINS_API_TOKEN = credentials("JENKINS_API_TOKEN")
```

Jenkins retrieves a secret stored in its Credentials Store using the credential ID.

The secret is then exposed as an environment variable for pipeline use.

**Security Note:**

Do not hardcode passwords or API tokens in a Jenkinsfile.

Instead, store them in Jenkins Credentials and retrieve them using `credentials()` or an appropriate credentials binding.

The value:

```groovy
DOCKER_PASS = 'dockerhub'
```

is only a literal string. It does not securely retrieve a Docker Hub password.

---

## 7. Stage: Cleanup Workspace

### Code

```groovy
stage("Cleanup Workspace") {
    steps {
        cleanWs()
    }
}
```

### Explanation

The Jenkins Agent may contain files from previous builds.

Examples:
- Old JAR files
- Previous source code
- Temporary files
- Build output

`cleanWs()` removes the existing workspace files before starting a fresh build.

### Why do we use it?

To avoid interference from old files and ensure the build starts with a clean workspace.

### Example

Previous build:

```text
workspace/
    old-source-code/
    target/
    old-application.jar
```

After cleanup, the workspace is cleared so the next checkout and build can start fresh.

**Note:** `cleanWs()` requires the Workspace Cleanup plugin.

**Interview Answer:**

"We use cleanWs() to remove previous build files from the Jenkins workspace so that the new pipeline execution starts with a clean environment."

---

## 8. Stage: Checkout from SCM

### Code

```groovy
stage("Checkout from SCM") {
    steps {
        git branch: 'main',
            credentialsId: 'github',
            url: 'https://github.com/Ashfaque-9x/register-app'
    }
}
```

### Explanation

SCM stands for Source Code Management.

This stage downloads the application source code from GitHub into the Jenkins Agent workspace.

### Code Explanation

| Parameter | Meaning |
|---|---|
| `git` | Jenkins Git checkout step |
| `branch: 'main'` | Checkout the main branch |
| `credentialsId: 'github'` | Use Jenkins credentials with ID github |
| `url` | GitHub repository URL |

### Why do we use it?

Jenkins needs the application's source code to perform the build and testing process.

### Example Repository

```text
register-app/
├── src/
│   ├── main/
│   └── test/
├── pom.xml
├── Dockerfile
└── README.md
```

After checkout, these files become available in the Agent's workspace.

**Interview Answer:**

"The checkout stage retrieves the application source code from GitHub using the configured repository URL and branch. Jenkins stores the code in the Agent's workspace so that subsequent stages can build and test it."

---

## 9. Stage: Build Application

### Code

```groovy
stage("Build Application") {
    steps {
        sh "mvn clean package"
    }
}
```

### Explanation

This stage executes the Maven command on the Jenkins Agent.

```bash
mvn clean package
```

### Command Breakdown

| Command | Meaning |
|---|---|
| `mvn` | Execute Maven |
| `clean` | Remove previous build output, typically the target directory |
| `package` | Compile, test, and package the application according to Maven's lifecycle |

### What happens internally?

1. Maven reads the `pom.xml` file.
2. Maven resolves and downloads required dependencies.
3. Java source code is compiled.
4. Tests are executed as part of the Maven lifecycle.
5. The application is packaged into a JAR or WAR.

### Example Output

```text
target/register-app-1.0.0.jar
```

### Why do we use it?

We need to convert application source code into a deployable artifact.

**Interview Answer:**

"The build stage uses Maven to clean the previous build output, compile the Java source code, resolve dependencies, execute tests as part of the lifecycle, and package the application into a JAR or WAR file."

---

## 10. Stage: Test Application

### Code

```groovy
stage("Test Application") {
    steps {
        sh "mvn test"
    }
}
```

### Explanation

This stage executes the Maven test lifecycle to run automated tests.

Examples:
- Unit tests
- Service layer tests
- Controller tests

### Why do we use it?

Testing helps verify that the application behaves correctly before proceeding to later pipeline stages.

### Expected Result

If tests pass:

```text
BUILD SUCCESS
```

If tests fail:

```text
BUILD FAILURE
```

Jenkins normally marks the pipeline as failed when the Maven command exits with a non-zero status.

**Interview Answer:**

"The test stage executes automated tests using Maven to validate the application's functionality. If the tests fail, Jenkins can stop the pipeline and prevent further deployment stages from executing."

---

## 11. Important Maven Lifecycle Point

The pipeline executes:

```bash
mvn clean package
```

Then:

```bash
mvn test
```

Maven's package lifecycle already executes the test phase by default.

Therefore, the tests may run twice.

### Option 1: Build without running tests

```groovy
stage("Build Application") {
    steps {
        sh "mvn clean package -DskipTests"
    }
}

stage("Test Application") {
    steps {
        sh "mvn test"
    }
}
```

Here:
- Build stage compiles and packages the application while skipping test execution.
- Test stage executes the tests separately.

### Option 2: Use the standard lifecycle

```groovy
stage("Build Application") {
    steps {
        sh "mvn clean package"
    }
}
```

Here, Maven runs the tests as part of the package lifecycle.

A separate test stage is not required unless we want a distinct testing stage in Jenkins.

---

## 12. Complete Pipeline in Simple English

The pipeline executes on a dedicated Jenkins Agent.

First, Jenkins selects the Agent and configures the required JDK and Maven tools.

Then it defines environment variables such as the application name, release version, and Docker image information.

Next, Jenkins cleans the old workspace and downloads the application source code from GitHub using the configured credentials.

After checkout, Maven builds the Java application, resolves dependencies, compiles the source code, and generates a JAR file.

Finally, Jenkins executes automated tests to verify the application.

If the build and tests succeed, the pipeline can continue to later stages such as Docker image creation, pushing the image to Docker Hub, and deploying the application.

### Final Interview Answer

"This Jenkins pipeline runs on a dedicated Agent. It first configures the required JDK and Maven tools, defines environment variables, cleans the previous workspace, and checks out the source code from GitHub. Maven then compiles and packages the Java application into a JAR file, and automated tests are executed to validate the application. Once the build and testing stages succeed, the pipeline can proceed to Docker image creation and deployment."

