# K3s Lab — Terraform + Ansible + Hetzner Cloud

Infrastructure-as-Code project that provisions a two-node k3s (Kubernetes) cluster on Hetzner Cloud using Terraform and configures it with Ansible.

## What it does

- **Terraform** creates a private network (10.10.0.0/16), subnet (10.10.1.0/24), firewall rules, SSH key, two servers (master + worker), and auto-generates the Ansible inventory.
- **Ansible** configures both nodes and installs k3s (master + agent join).
- **kubectl** manages the cluster from a local machine.
- **NodePort** exposes applications externally (verified with nginx, HTTP 200 OK).

## Architecture

- Hetzner Cloud, private network 10.10.0.0/16, subnet 10.10.1.0/24
- k3s-master: private IP 10.10.1.10
- k3s-worker: private IP 10.10.1.11
- Firewall: ports 22, 80, 443, 6443, 30000-32767
- SSH key: ~/.ssh/id_ed25519.pub

## Prerequisites

- Hetzner Cloud account and API token (Read & Write)
- SSH key ~/.ssh/id_ed25519
- Terraform, Ansible, kubectl

## How to run

1. Create infrastructure:

   cd terraform
   export TF_VAR_hcloud_token="your_token"
   terraform init
   terraform apply

2. Configure servers and install k3s:

   cd ../ansible
   ansible-playbook -i inventory/hosts.ini site.yml

3. Verify cluster:

   kubectl get nodes
   kubectl get pods -A

## How to verify it works

kubectl create deployment nginx --image=nginx --replicas=2
kubectl expose deployment nginx --port=80 --type=NodePort
kubectl get svc nginx
curl -I http://<node-IP>:<NodePort>

Expected response: HTTP/1.1 200 OK.

## How to destroy everything

cd terraform
terraform destroy

Important: destroy resources after learning to avoid charges.

## Troubleshooting

1. server type cx22 not found — replace with cpx22 in variables.tf
2. x509 certificate expired — sync time:
   sudo timedatectl set-ntp false
   sudo timedatectl set-time "YYYY-MM-DD HH:MM:SS"
3. Worker cannot reach master — enable private interface enp7s0 via netplan (dhcp4: true)
4. kubectl: connection refused — copy kubeconfig:
   cp ~/k3s-lab/ansible/kubeconfig ~/.kube/config

## What to show at an interview

1. kubectl get nodes — two nodes Ready
2. kubectl get pods -o wide — pods spread across nodes
3. kubectl get svc nginx — NodePort service
4. Open nginx page in browser
5. Why terraform.tfstate should be stored in a remote backend with locking
6. Why StrictHostKeyChecking=no is acceptable in a lab but not in production

---

# K3s Lab — Terraform + Ansible + Hetzner Cloud (Русская версия)

Учебный проект: развёртывание кластера k3s (Kubernetes) в облаке Hetzner Cloud с помощью Terraform и Ansible.

## Что это и зачем (простыми словами)

- Terraform — "строитель". Создаёт серверы, сеть и фаервол в облаке по коду.
- Ansible — "настройщик". Заходит по SSH и устанавливает пакеты и k3s.
- kubectl — "пульт". Запускает приложения в кластере.
- NodePort — "дверь". Открывает порт 30000-32767 на любой ноде для доступа снаружи.

## Архитектура

- Hetzner Cloud, приватная сеть 10.10.0.0/16, подсеть 10.10.1.0/24
- k3s-master: приватный IP 10.10.1.10
- k3s-worker: приватный IP 10.10.1.11
- Фаервол: порты 22, 80, 443, 6443, 30000-32767
- SSH-ключ: ~/.ssh/id_ed25519.pub

## Что нужно

- Аккаунт Hetzner Cloud и API-токен (Read & Write)
- SSH-ключ ~/.ssh/id_ed25519
- Terraform, Ansible, kubectl

## Как запустить

1. Создать инфраструктуру:

   cd terraform
   export TF_VAR_hcloud_token="ваш_токен"
   terraform init
   terraform apply

2. Настроить серверы и установить k3s:

   cd ../ansible
   ansible-playbook -i inventory/hosts.ini site.yml

3. Проверить кластер:

   kubectl get nodes
   kubectl get pods -A

## Как проверить, что всё работает

kubectl create deployment nginx --image=nginx --replicas=2
kubectl expose deployment nginx --port=80 --type=NodePort
kubectl get svc nginx
curl -I http://<IP-ноды>:<NodePort>

Ожидаемый ответ: HTTP/1.1 200 OK.

## Как всё удалить

cd terraform
terraform destroy

Важно: удалите ресурсы после обучения, чтобы не платить за серверы.

## Частые проблемы

1. server type cx22 not found — заменить на cpx22 в variables.tf
2. x509 certificate expired — синхронизировать время:
   sudo timedatectl set-ntp false
   sudo timedatectl set-time "YYYY-MM-DD HH:MM:SS"
3. Worker не видит master — включить приватный интерфейс enp7s0 через netplan (dhcp4: true)
4. kubectl: connection refused — скопировать kubeconfig:
   cp ~/k3s-lab/ansible/kubeconfig ~/.kube/config

## Что показать на собеседовании

1. kubectl get nodes — две ноды Ready
2. kubectl get pods -o wide — поды распределены по нодам
3. kubectl get svc nginx — сервис NodePort
4. Открытая страница nginx в браузере
5. Почему terraform.tfstate хранят в remote backend с блокировкой
6. Почему StrictHostKeyChecking=no допустим в учебном стенде, но не в проде
