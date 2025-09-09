#!/bin/bash  
set -x 
# set -u 
# sudo su -
# sudo su - ec2-user
# cd /home/ec2-user 

######################################################################################  
# yum update
######################################################################################  
# vi /etc/yum.repos.d/amazonlinux.repo
sudo sed -i 's/^repo_gpgcheck=1/repo_gpgcheck=0/' /etc/yum.repos.d/amazonlinux.repo
# vi /etc/yum.repos.d/kernel-livepatch.repo
sudo sed -i 's/^repo_gpgcheck=1/repo_gpgcheck=0/' /etc/yum.repos.d/kernel-livepatch.repo
sudo yum clean all
# Update the system  
echo "Updating the system..."  
sudo yum update -y

######################################################################################  
# Disable SELinux 
######################################################################################  
# SELinux should be disabled
# sestatus
# vi /etc/selinux/config
# getenforce
sudo sed -i 's/^SELINUX=enforcing/SELINUX=disabled/' /etc/selinux/config  

######################################################################################  
# Install packages
######################################################################################   
yum install telnet -y

# Define the packages to be installed  
#packages=( 
#  "git"
#  "jq"
#  "wget"
#  "curl"
#  "telnet"
#  "nc"
#  "nmap"
#  "nss"
#  "ntp"
#  "dos2unix"
#  "java-1.8.0-openjdk-devel"
#)

######################################################################################  
# reboot EC2
###################################################################################### 
# reboot 
#######################
# Updating packages
######################################################################################  
# Installing Python Tools
######################################################################################  
PYTHON_VERSION="3.12.2"
PYTHON_DOWNLOAD_URL="https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz"
PYTHON_TGZ_FILE="Python-${PYTHON_VERSION}.tgz"
echo "Starting Python ${PYTHON_VERSION} installation script for Amazon Linux 2023..."
# Step 1: Update the system and install necessary build tools
echo "Updating system packages and installing development dependencies..."
sudo dnf update -y
sudo dnf groupinstall "Development Tools" -y
sudo dnf install -y openssl-devel bzip2-devel libffi-devel zlib-devel wget make
# Step 2: Download and extract the Python source code
echo "Downloading Python ${PYTHON_VERSION} source code..."
cd /usr/src
sudo wget "${PYTHON_DOWNLOAD_URL}"
echo "Extracting ${PYTHON_TGZ_FILE}..."
sudo tar xzf "${PYTHON_TGZ_FILE}"
# Step 3: Configure, compile, and install Python
echo "Configuring and compiling Python from source..."
cd "Python-${PYTHON_VERSION}"
sudo ./configure --enable-optimizations
sudo make altinstall
# Step 4: Verify the installation
echo "Verifying Python installation..."
if command -v python3.12 >/dev/null 2>&1; then
  echo "Python 3.12 installed successfully."
else
  echo "Python 3.12 installation failed."
  exit 1
fi
# Step 5: Install and upgrade pip
echo "Installing and upgrading pip for Python 3.12..."
python3.12 -m ensurepip --upgrade
python3.12 -m pip install --upgrade pip
# Step 6: Clean up source files
echo "Cleaning up source files..."
cd /usr/src
sudo rm -rf "Python-${PYTHON_VERSION}" "${PYTHON_TGZ_FILE}"
echo "Python Installation completed!"
######################################################################################  
# Installing Boto3 and AWS CLI
######################################################################################  
echo "Installing boto3, awscli, boto, and ansible..."
/usr/local/bin/pip3.12 install boto3==1.36.2 \
  && /usr/local/bin/pip3.12 install awscli==1.37.2 \
  && /usr/local/bin/pip3.12 install boto==2.49.0 \
  && /usr/local/bin/pip3.12 install ansible || true
echo "Boto3, AWS CLI, and Ansible Installation completed!"
######################################################################################  
# Installing Other Packages
######################################################################################  
# List of packages to install
packages=(
  "git"
  "jq"
  "wget"
  "curl"
  "telnet"
  "nc"
  "nmap"
  "nss"
  "ntp"
  "dos2unix"
  "java-1.8.0-openjdk-devel"
  "nfs-utils"
  "ca-certificates"
  "yum-plugin-priorities"
)
echo "Updating system..."
sudo yum update -y
echo "Installing packages..."
for pkg in "${packages[@]}"; do
  echo "Installing $pkg..."
  sudo yum install -y "$pkg"
done
echo "All packages installed successfully."