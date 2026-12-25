# Jenkins Master–Agent Architecture

## Ubuntu system setup
sudo apt update
sudo apt upgrade -y
sudo nano /etc/hostname
sudo init 6



## Java installation
sudo apt install openjdk-17-jre -y
java -version



## Jenkins service
sudo systemctl enable jenkins
sudo systemctl start jenkins
sudo systemctl status jenkins



## SSH key generation
ssh-keygen -t ed25519
cd ~/.ssh
ls -la
cat ~/.ssh/id_ed25519.pub

## SSH configuration
sudo nano /etc/ssh/sshd_config
sudo systemctl reload ssh
sudo systemctl status ssh



## Docker Agent
sudo apt install docker.io -y
sudo systemctl enable --now docker
sudo usermod -aG docker ubuntu
sudo init 6
docker --version
docker ps



























## Copy this section into your practical notebook for quick command revision.
Ubuntu Setup
sudo apt update
sudo apt upgrade -y


PostgreSQL Installation
sudo apt update
sudo apt install postgresql postgresql-contrib -y
sudo systemctl enable postgresql
sudo systemctl status postgresql


PostgreSQL Database Setup
sudo passwd postgres
su - postgres
createuser sonar
psql


Inside PostgreSQL:
ALTER USER sonar WITH ENCRYPTED password 'sonar';
CREATE DATABASE sonarqube OWNER sonar;
GRANT ALL PRIVILEGES ON DATABASE sonarqube TO sonar;
\q


exit


Java Installation
sudo apt update
sudo apt install temurin-17-jdk -y
java --version


Linux Kernel Tuning
sudo vim /etc/security/limits.conf


sonarqube   -   nofile   65536
sonarqube   -   nproc    4096


sudo vim /etc/sysctl.conf


vm.max_map_count = 262144


sudo reboot


SonarQube Installation
sudo wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-9.9.0.65466.zip
sudo apt install unzip -y
sudo unzip sonarqube-9.9.0.65466.zip -d /opt
sudo mv /opt/sonarqube-9.9.0.65466 /opt/sonarqube


User and Permissions
sudo groupadd sonar
sudo useradd -c "user to run SonarQube" -d /opt/sonarqube -g sonar sonar
sudo chown sonar:sonar /opt/sonarqube -R


Database Configuration
sudo vim /opt/sonarqube/conf/sonar.properties


sonar.jdbc.username=sonar
sonar.jdbc.password=sonar
sonar.jdbc.url=jdbc:postgresql://localhost:5432/sonarqube


Service Configuration
sudo vim /etc/systemd/system/sonar.service
sudo systemctl daemon-reload
sudo systemctl start sonar
sudo systemctl enable sonar
sudo systemctl status sonar


Log Monitoring
sudo tail -f /opt/sonarqube/logs/sonar.log


Web Access
http://<SONARQUBE_PUBLIC_IP>:9000
