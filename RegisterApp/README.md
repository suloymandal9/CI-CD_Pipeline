# DevOps Learning Hub – Registration Portal

A small Java/Maven multi-module web application packaged as a WAR and served by Apache Tomcat. The registration page is a front-end demo with browser-side validation and a success message; it does not save registrations to a database or send them to a backend.

## Technology stack
- Java and Maven
- JSP / HTML / CSS / JavaScript
- Apache Tomcat (WAR deployment)
- Jenkins pipeline for build, tests, SonarQube analysis, Docker image build/push, and Trivy image scan

## Run locally
1. Install JDK 17 and Maven.
2. From the project root, run `mvn clean package`.
3. Find the generated WAR under `webapp/target/`.
4. Deploy the WAR to a compatible Tomcat server, or build the Docker image using the included Dockerfile after the Maven build.

## CI/CD pipeline
The included `Jenkinsfile` is a sample pipeline. Before using it, update the SCM repository URL, Docker Hub image namespace, Jenkins tool names, and credential IDs to match your own Jenkins setup. Store secrets in Jenkins Credentials; do not commit passwords or tokens into source control. The pipeline also triggers a separate CD job, which must exist and be configured in Jenkins.

## Project improvement
The registration page has been restyled as a responsive learning portal, with email/phone/password validation, a DevOps learning-track selector, and a client-side confirmation message.

## Current limitation
This is a portfolio/practice demo, not a production registration service. The form does not persist user information. A real system would need a backend endpoint, secure password handling, database storage, and appropriate privacy/security controls.
