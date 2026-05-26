# 🚀 DevExpert-Ansible

<div align="center">

![Ansible](https://img.shields.io/badge/Ansible-Automation-red?logo=ansible)
![Docker](https://img.shields.io/badge/Docker-Containers-blue?logo=docker)
![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04-E95420?logo=ubuntu)
![NGINX](https://img.shields.io/badge/Nginx-WebServer-green?logo=nginx)
![Status](https://img.shields.io/badge/Status-Working-success)
![IaC](https://img.shields.io/badge/IaC-Infrastructure_as_Code-purple)

### Configuration Management Lab using Docker + Ansible

</div>

---

# 📖 Project Overview

This project demonstrates a complete **Ansible Configuration Management Lab** using Docker containers.

The environment includes:

- ✅ One **Ansible Controller**
- ✅ Two **Managed Nodes**
- ✅ SSH Key Automation
- ✅ NGINX Deployment using Ansible
- ✅ Jinja2 Templates
- ✅ Handlers
- ✅ Idempotent Playbooks
- ✅ Docker Networking

The goal of this project is to demonstrate practical understanding of:

- Infrastructure as Code (IaC)
- Configuration Management
- Automation
- Docker Networking
- Linux Administration
- Ansible Architecture

---

# 🏗️ Architecture

```text
                 +----------------------+
                 |  ansible-control     |
                 |----------------------|
                 | Ansible Installed    |
                 | SSH Keys             |
                 | Playbooks            |
                 +----------+-----------+
                            |
         -----------------------------------------
         |                                       |
+--------+--------+                 +------------+--------+
|      node1      |                 |      node2          |
|-----------------|                 |---------------------|
| Ubuntu 22.04    |                 | Ubuntu 22.04        |
| SSH Server      |                 | SSH Server          |
| Python3         |                 | Python3             |
| NGINX           |                 | NGINX               |
+-----------------+                 +---------------------+
```

---

# 📂 Project Structure

```text
DevExpert-Ansible/
│
├── Dockerfile
├── Dockerfile.control
├── docker-compose.yml
├── entrypoint.sh
├── ansible.cfg
├── inventory.ini
├── README.md
│
├── playbooks/
│   ├── install_nginx.yml
│   └── deploy_website.yml
│
└── templates/
    ├── nginx.conf.j2
    └── index.html.j2
```

---

# 📦 File Explanations

---

# 🐳 Dockerfile

Builds the image used for:

- `node1`
- `node2`

These are the managed servers controlled by Ansible.

## Content

```dockerfile
FROM ubuntu:22.04
```

Uses Ubuntu 22.04 as the base image.

---

```dockerfile
ENV DEBIAN_FRONTEND=noninteractive
```

Prevents apt from opening interactive prompts during build.

---

```dockerfile
RUN apt update && apt install -y \
    openssh-server \
    sudo \
    python3 \
    python3-pip \
    curl \
    git \
    vim \
    net-tools \
    iputils-ping
```

Installs required packages.

| Package | Purpose |
|---|---|
| openssh-server | Allows Ansible SSH connections |
| sudo | Enables privilege escalation |
| python3 | Required by Ansible modules |
| curl | Network testing |
| git | Git operations |
| vim | File editing |
| net-tools | Network troubleshooting |
| iputils-ping | Connectivity testing |

---

```dockerfile
useradd -m -s /bin/bash ubuntu
```

Creates the automation user.

---

```dockerfile
echo 'ubuntu ALL=(ALL) NOPASSWD:ALL'
```

Allows sudo without password.

Required for:

```yaml
become: true
```

---

```dockerfile
CMD ["/usr/sbin/sshd", "-D"]
```

Starts SSH server and keeps container alive.

---

# 🖥️ Dockerfile.control

Builds the Ansible Controller.

## Installed Components

| Package | Purpose |
|---|---|
| ansible | Automation engine |
| openssh-client | SSH client |
| sshpass | Automates initial SSH password authentication |
| python3 | Runtime |
| git | Git operations |

---

```dockerfile
ENV ANSIBLE_CONFIG=/ansible/ansible.cfg
```

Forces Ansible to use the project configuration file.

Important because Docker Desktop on Windows mounts volumes as world-writable.

---

```dockerfile
WORKDIR /ansible
```

Sets working directory inside container.

---

```dockerfile
ENTRYPOINT ["/entrypoint.sh"]
```

Runs bootstrap automation script automatically.

---

# ⚙️ entrypoint.sh

Bootstrap script executed when the controller starts.

## Responsibilities

### 1️⃣ Create SSH Directory

```bash
mkdir -p /root/.ssh
```

Creates SSH configuration folder.

---

### 2️⃣ Generate SSH Keys

```bash
ssh-keygen -t rsa -b 4096
```

Creates:

- `id_rsa`
- `id_rsa.pub`

---

### 3️⃣ Wait for Nodes

```bash
until sshpass ...
```

Ensures SSH service is available on both nodes.

---

### 4️⃣ Copy SSH Keys

```bash
ssh-copy-id
```

Copies public key to nodes.

Enables passwordless authentication.

---

### 5️⃣ Keep Container Running

```bash
tail -f /dev/null
```

Prevents container exit.

---

# ⚙️ ansible.cfg

Main Ansible configuration file.

## Content

```ini
[defaults]
inventory = inventory.ini
host_key_checking = False
retry_files_enabled = False
stdout_callback = yaml
```

---

## Configuration Explanation

| Setting | Purpose |
|---|---|
| inventory | Defines inventory file |
| host_key_checking | Disables SSH trust prompt |
| retry_files_enabled | Prevents `.retry` files |
| stdout_callback | Cleaner YAML output |

---

# 🖧 inventory.ini

Defines managed hosts.

## Content

```ini
[web]
node1
node2
```

Creates a group named:

```text
web
```

---

```ini
[web:vars]
ansible_user=ubuntu
```

SSH username used by Ansible.

---

```ini
ansible_ssh_private_key_file=/root/.ssh/id_rsa
```

Specifies private SSH key.

---

```ini
ansible_python_interpreter=/usr/bin/python3
```

Forces Python 3 usage.

---

# 🐳 docker-compose.yml

Defines the entire lab environment.

---

## Services

### ansible-control

The automation controller.

---

### node1 / node2

Managed servers.

---

## Networks

```yaml
networks:
  ansible-net:
    driver: bridge
```

Creates isolated Docker bridge network.

Enables container DNS resolution:

```text
node1
node2
ansible-control
```

---

## Port Mapping

```yaml
8081:80
8082:80
```

Maps NGINX containers to localhost.

| URL | Target |
|---|---|
| localhost:8081 | node1 |
| localhost:8082 | node2 |

---

# 📜 Playbooks

---

# install_nginx.yml

Installs NGINX on all web servers.

## Content

```yaml
hosts: web
```

Targets:

- node1
- node2

---

```yaml
become: true
```

Uses sudo privileges.

---

```yaml
apt:
  name: nginx
  state: present
```

Ensures NGINX is installed.

---

# 🌐 deploy_website.yml

Deploys the website and NGINX configuration.

---

## Variables

```yaml
vars:
  site_title
  site_heading
  environment_name
```

Dynamic values injected into templates.

---

## Template Deployment

```yaml
template:
```

Uses Jinja2 rendering engine.

---

## Handlers

```yaml
notify: Restart nginx
```

Triggers restart only when changes occur.

---

# 🎨 Templates

---

# nginx.conf.j2

Dynamic NGINX configuration template.

---

# index.html.j2

Dynamic HTML page using Jinja2 variables.

---

# 🔁 Idempotency

One of Ansible’s most important concepts.

Running the same playbook multiple times produces the same final state.

## Example

### First Run

```text
changed=1
```

### Second Run

```text
changed=0
```

This means:

✅ No unnecessary changes  
✅ Safe re-execution  
✅ Predictable automation

---

# 🚀 How to Run the Project

---

# 1️⃣ Clone Repository

```bash
git clone https://github.com/sagiv-Ha/DevExpert-Ansible.git
cd DevExpert-Ansible
```

---

# 2️⃣ Start Environment

```bash
docker compose up -d --build
```

---

# 3️⃣ Enter Controller

```bash
docker compose exec ansible-control bash
```

---

# 4️⃣ Verify Connectivity

```bash
ansible all -m ping
```

Expected output:

```text
node1 | SUCCESS => pong
node2 | SUCCESS => pong
```

---

# 5️⃣ Install NGINX

```bash
ansible-playbook playbooks/install_nginx.yml
```

---

# 6️⃣ Deploy Website

```bash
ansible-playbook playbooks/deploy_website.yml
```

---

# 7️⃣ Access Website

Open browser:

```text
http://localhost:8081
http://localhost:8082
```

---

# 🧪 Troubleshooting

---

## SSH Connection Problems

Check containers:

```bash
docker compose ps
```

---

## Verify Logs

```bash
docker compose logs ansible-control
```

---

## Test Connectivity

```bash
ansible all -m ping
```

---

## Rebuild Environment

```bash
docker compose down
docker compose up -d --build
```

---

# 📚 Technologies Used

| Technology | Purpose |
|---|---|
| Ansible | Configuration Management |
| Docker | Containerization |
| Ubuntu | Linux Environment |
| NGINX | Web Server |
| YAML | Infrastructure as Code |
| Jinja2 | Dynamic Templates |

---

# 🎯 Learning Objectives

This project demonstrates understanding of:

- Configuration Management
- Infrastructure as Code
- Docker Networking
- Linux Administration
- SSH Automation
- Ansible Playbooks
- Templates
- Handlers
- Idempotency
- Automation Workflows

---

# 👨‍💻 Author

### Sagiv Harir

DevOps & Infrastructure Automation Lab

---

# ⭐ Final Result

✅ Fully Automated Environment  
✅ Infrastructure as Code  
✅ Dynamic Website Deployment  
✅ Dockerized Ansible Lab  
✅ Production-Style Automation Concepts