## Jenkins Master–Agent Architecture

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
