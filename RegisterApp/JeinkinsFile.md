1. Overall pipeline flow
Jenkins Controller

Manages and schedules pipeline

Jenkins Agent

Runs pipeline stages

Cleanup

Remove old files

Checkout

Download source code

Build

Compile and package

Test

Run test cases

The goal is to automate the process of taking application source code from GitHub, building it, and testing it.
2. Pipeline declaration
pipeline {

What it means: Start defining a Jenkins Declarative Pipeline.

A pipeline is a sequence of automated tasks that Jenkins performs.

For example:
- Download code
- Build application
- Test application
- Create Docker image
- Deploy application
pipeline { } is the main block that contains the pipeline configuration.
3. Agent selection
agent { label 'Jenkins-Agent' }

What it means: Tell Jenkins to execute this pipeline on an Agent that has the label Jenkins-Agent.

Why?

The Controller manages the pipeline, but the Agent performs the actual work.

Example:

Your Controller is running on one EC2 instance, and your Agent is running on another EC2 instance.

The Controller assigns this pipeline to the Agent, and the Agent executes the commands.
4. Tools configuration
tools {
    jdk 'Java17'
    maven 'Maven3'
}

Here, we specify which JDK and Maven installations Jenkins should use for this pipeline.
Configuration	Meaning
jdk 'Java17'	Use the JDK installation named Java17
maven 'Maven3'	Use the Maven installation named Maven3
These names must match the tool names configured in Jenkins under Manage Jenkins → Tools.

Why?

The Java application needs Java to compile, and Maven is used to build the application.

Jenkins can prepare the configured tools on the Agent if automatic installation is enabled and required.
5. Environment variables
environment {
    APP_NAME = "register-app-pipeline"
    RELEASE = "1.0.0"
    DOCKER_USER = "ashfaque9x"
    DOCKER_PASS = 'dockerhub'
    IMAGE_NAME = "${DOCKER_USER}" + "/" + "${APP_NAME}"
    IMAGE_TAG = "${RELEASE}-${BUILD_NUMBER}"
    JENKINS_API_TOKEN = credentials("JENKINS_API_TOKEN")
}

The environment block defines variables that can be used throughout the pipeline.

Think of variables as storing values so you don't need to repeatedly type them.
Explain each variable
Variable	Meaning
APP_NAME	Application name
RELEASE	Release version
DOCKER_USER	Docker Hub username
DOCKER_PASS	Variable intended to hold Docker password/credential reference
IMAGE_NAME	Docker image repository name
IMAGE_TAG	Version/tag of the Docker image
JENKINS_API_TOKEN	Loads a Jenkins credential into an environment variable
Example
APP_NAME = "register-app-pipeline"
DOCKER_USER = "ashfaque9x"

Instead of manually writing:
ashfaque9x/register-app-pipeline

we construct it using:
IMAGE_NAME = "${DOCKER_USER}" + "/" + "${APP_NAME}"

So the resulting image name becomes:
ashfaque9x/register-app-pipeline

What is BUILD_NUMBER?
IMAGE_TAG = "${RELEASE}-${BUILD_NUMBER}"

BUILD_NUMBER is a Jenkins-provided environment variable representing the current build's number.

For example:
- Release = 1.0.0
- Build number = 15
Then:
IMAGE_TAG = 1.0.0-15

This helps identify different builds of the application.

Important security note: DOCKER_PASS = 'dockerhub' is just a plain string here, not a securely loaded Docker Hub password. In a real pipeline, use Jenkins Credentials for the Docker Hub credential rather than hardcoding a password.
6. Stage: Cleanup Workspace
stage("Cleanup Workspace"){
    steps {
        cleanWs()
    }
}

What is happening?
Jenkins Agent may have old files from previous builds.

For example, the previous build might have:
- Old JAR files
- Downloaded source code
- Temporary files
- Build output
cleanWs() removes the files from the Jenkins workspace before starting a fresh build.

Why?

To avoid interference from old build files and ensure a clean workspace.

(Example)

Suppose yesterday's build generated register-app.jar.

Today, Jenkins starts a new build. Cleanup removes the old workspace files so the new build starts fresh.

Note: cleanWs() requires the Workspace Cleanup plugin.
7. Stage: Checkout from SCM
stage("Checkout from SCM"){
    steps {
        git branch: 'main',
            credentialsId: 'github',
            url: 'https://github.com/Ashfaque-9x/register-app'
    }
}

What is happening?
Jenkins downloads the application source code from GitHub into the Agent's workspace.
Part	Meaning
git	Jenkins Git checkout step
branch: 'main'	Checkout the main branch
credentialsId: 'github'	Use the GitHub credentials saved in Jenkins
url	GitHub repository URL
Why?
Jenkins needs the source code to build the application.

For example, your repository contains:
register-app/
├── src/
├── pom.xml
├── Dockerfile
└── README.md

After checkout, these files become available in the Agent's workspace.

Important: The github credential ID must match the ID configured in Jenkins Credentials. For a public repository, credentials may not be required.
8. Stage: Build Application
stage("Build Application"){
    steps {
        sh "mvn clean package"
    }
}

What is happening?
Jenkins executes the Maven command on the Agent.
mvn clean package

Let's break it down.
Command	Meaning
mvn	Run Maven
clean	Remove previous build output, typically the target directory
package	Compile, test as part of Maven's lifecycle, and package the application
What happens internally?
1. Maven reads the pom.xml file.
2. Downloads required dependencies if not already available.
3. Compiles Java source code.
4. Runs tests configured in Maven's lifecycle.
5. Packages the application into a JAR or WAR.
Example output:
target/register-app-1.0.0.jar

Why?

We need to convert source code into a deployable application artifact.
9. Stage: Test Application
stage("Test Application"){
    steps {
        sh "mvn test"
    }
}

What is happening?
Jenkins executes Maven's test lifecycle to run the application's automated tests.

For example:
- Unit tests
- Service layer tests
- Controller tests
If tests pass:
BUILD SUCCESS

If tests fail:
BUILD FAILURE

Why?

To check whether the application behaves correctly before moving to later CI/CD stages.
10. Important observation about your pipeline
Your pipeline executes:
mvn clean package

Then again:
mvn test

The package lifecycle already includes the test phase by default. So the test stage may execute tests a second time.

A cleaner pipeline could use:
stage("Build Application"){
    steps {
        sh "mvn clean package -DskipTests"
    }
}

stage("Test Application"){
    steps {
        sh "mvn test"
    }
}

Or simply keep mvn clean package and remove the separate test stage if you don't need a distinct testing stage.
11. Full pipeline in simple English
Interview answer:

"This Jenkins pipeline runs on a dedicated Jenkins Agent. First, it configures the required JDK and Maven tools and defines environment variables. Then it cleans the previous workspace, checks out the source code from GitHub using Jenkins credentials, builds the Java application using Maven, and runs automated tests. If the build and tests succeed, we can proceed to later stages such as Docker image creation and deployment."
