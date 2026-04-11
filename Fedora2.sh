#!/bin/bash

#make sure to add server name & IP address in /etc/hosts file
local_ip="$(ip --json addr show eth0 | jq -r '.[0].addr_info[] | select(.family == "inet") | .local')"
echo "$local_ip"
sudo sed -i '$a $local_ip' /etc/hosts
# Manuall add IP address of server in /etc/hosts
#192.168.137.130 VM1
#192.168.137.131 FedoraServer2
#192.168.137.132 FedoraServer3
#192.168.137.133 FedoraServer4
#192.168.137.134 FedoraServer5
#f192.168.137.135 FedoraServer6


#update change /etc/keepalived/keepalived.conf
#https://andreaskaris.github.io/blog/openshift/kubernetes_cluster/
# interface eth0

#start
echo "################################################################################################"
echo " Procedure to install	Docker	Kubernetes	Helm	CRI	Keepalive 	HAProxy	Security	 		 "
echo "################################################################################################"
#clear existing config files
sudo rm -f /etc/keepalived/keepalived.conf
sudo rm -f /etc/haproxy/haproxy.cfg
#sudo systemctl disable --now firewalld



#GPG keyupdate
#sudo dnf update

echo "################################################################################################"
echo "###Docker###"
echo "################################################################################################"
# Set up the repository: Install dnf-plugins-core and add the stable Docker repository:
#Install dnf-plugins-core and add the stable Docker repository:sudo dnf -y install dnf-plugins-core
sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo

#Install Docker Engine: Install the latest version of Docker Engine, CLI, and Containerd:
sudo dnf install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y

# Start and Enable Docker: Start the Docker daemon and configure it to run at boot:
sudo systemctl start docker
sudo systemctl enable docker

# Verify Installation: Check that Docker is running correctly by running the hello-world image:
sudo docker run hello-world


echo "################################################################################################"
echo "###Kubernetes###"   ver 1.35
echo "################################################################################################"
# 1. Update packages and install prerequisites
#sudo apt-get update
sudo sudo dnf install ca-certificates curl
# 2. Download the public signing key for the 1.28 repository
sudo mkdir -p /etc/yum.repos.d/kubernetes.repo
# Add Kubernetes repo
#cat <<EOF | sudo tee /etc/yum.repos.d/kubernetes.repo
#[kubernetes]
#name=Kubernetes
#baseurl=https://pkgs.k8s.io/core:/stable:/v1.35/rpm/
#enabled=1
#gpgcheck=1
#gpgkey=https://pkgs.k8s.io/core:/stable:/v1.35/rpm/repodata/repomd.xml.key
#EOF
sudo dnf install -y kubelet kubeadm kubectl
# Prevent automatic upgrades
sudo dnf install 'dnf-command(versionlock)'
sudo dnf versionlock add kubelet kubeadm kubectl
# 5. Verify Installation
kubeadm version
kubectl version --client
sudo systemctl enable --now kubelet
# 6. Initialize Cluster (Control Plane) 
#sudo kubeadm init --pod-network-cidr=10.244.0.0/16



echo "################################################################################################"
echo "###Helm###"
echo "################################################################################################"
# Helm
#curl https://baltocdn.com/helm/signing.asc | sudo apt-key add -
#sudo apt-get install apt-transport-https --yes
#echo "deb https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
#sudo apt-get update
#sudo apt-get install helm
# Helm
#curl https://baltocdn.com/helm/signing.asc | sudo apt-key add -
#sudo apt-get install apt-transport-https --yes
#echo "deb https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
#sudo apt-get update
#sudo apt-get install helm
# 1.Update system packages and install prerequisites:
#sudo apt-get update
sudo apt-get install curl gpg apt-transport-https --yes
## 2.Add the GPG key for the Helm repository:
#curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
# 3.Add the Helm APT repository to your sources list:
#echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list > /dev/null
# 4. Update your package list and install Helm:
#sudo apt-get update
sudo dnf install helm
# 5. Verify the installation:
helm version


echo "################################################################################################"
echo "###CRI###"
echo "################################################################################################"
#CRI
#sudo rm /etc/containerd/config.toml
#sudo containerd config default | sudo tee /etc/containerd/config.toml
#sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml  
#sudo systemctl enable containerd && sudo systemctl enable kubelet && sudo systemctl restart kubelet && sudo systemctl restart containerd
#sudo crictl config --set runtime-endpoint=unix:///run/containerd/containerd.sock --set image-endpoint=unix:///run/containerd/containerd.sock
#nstall containerd.io: Run the following commands to set up the Docker repository and install containerd.io
#sudo apt-get update && sudo apt-get install -y ca-certificates curl gnupg
#sudo install -m 0755 -d /etc/apt/keyrings
#curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
#sudo chmod a+r /etc/apt/keyrings/docker.gpg
#echo "deb [arch="$(dpkg --print-architecture)" signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu "$(. /etc/os-release && echo "$VERSION_CODENAME")" stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
#sudo apt-get update && sudo apt-get install -y containerd.io
sudo dnf install containerd.io
# install same version as kebernetes 1.35
sudo dnf install cri-tools1.35
#Configure systemd cgroup driver: Generate default configuration and enable SystemdCgroup.
sudo mkdir -p /etc/containerd
sudo rm /etc/containerd/config.toml
sudo containerd config default | sudo tee /etc/containerd/config.toml > /dev/null
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
#the following will fixed the connection error

sudo sed -i '$a     [plugins.'io.containerd.grpc.v1.cri'.containerd.runtimes.runc.options]' /etc/containerd/config.toml
sudo sed -i '$a        SystemdCgroup = true' /etc/containerd/config.toml

sudo systemctl enable containerd && sudo systemctl enable kubelet && sudo systemctl restart kubelet && sudo systemctl restart containerd

sudo crictl config --set runtime-endpoint=unix:///run/containerd/containerd.sock --set image-endpoint=unix:///run/containerd/containerd.sock

echo "################################################################################################"
echo "###KeepAlive HAProxy###"
echo "################################################################################################"
#Install Keepalived and HAProxy
#Only do this on the MASTER nodes
sudo sudo dnf install haproxy
haproxy -v
sudo dnf install keepalived
sudo systemctl enable --now keepalived
keepalived --version




echo "################################################################################################"
echo "###Security###"
echo "################################################################################################"
#Security
# 1. This section disables swap and installs firewalld.
sudo echo -n | sudo tee /etc/selinux/config
sudo swapoff -a && sudo sed -i.bak -r 's/(.+ swap .+)/#\1/' /etc/fstab 
sudo sed -i 's/^SELINUX=enforcing$/SELINUX=permissive/' /etc/selinux/config
sudo dnf install firewalld
sudo systemctl start firewalld
# 2a. Master Node --- do this only in master node only
sudo firewall-cmd --permanent --add-port=6443/tcp
sudo firewall-cmd --permanent --add-port=2379-2380/tcp
sudo firewall-cmd --permanent --add-port=10250/tcp
sudo firewall-cmd --permanent --add-port=10251/tcp
sudo firewall-cmd --permanent --add-port=10252/tcp
sudo firewall-cmd --permanent --add-port=8443/tcp
sudo firewall-cmd --add-rich-rule='rule protocol value="vrrp" accept' --permanent
sudo firewall-cmd --reload
sudo modprobe br_netfilter
sudo sh -c "echo '1' > /proc/sys/net/bridge/bridge-nf-call-iptables"
sudo sh -c "echo '1' > /proc/sys/net/ipv4/ip_forward"
sudo firewall-cmd --permanent --add-port=10250/tcp
sudo firewall-cmd --permanent --add-port=30000-32767/tcp   
sudo firewall-cmd --reload
sudo modprobe br_netfilter
sudo sh -c "echo '1' > /proc/sys/net/bridge/bridge-nf-call-iptables"
sudo sh -c "echo '1' > /proc/sys/net/ipv4/ip_forward"
# 3. THIS ISNT PERMANENT
sudo iptables -P INPUT ACCEPT
sudo iptables -P FORWARD ACCEPT
sudo iptables -P FORWARD ACCEPT 
sudo iptables -F
sudo sysctl --system

# 2b. Worker Node -- do this in worker node only
#sudo firewall-cmd --permanent --add-port=10250/tcp
#sudo firewall-cmd --permanent --add-port=30000-32767/tcp   
#sudo firewall-cmd --reload
#sudo modprobe br_netfilter
#sudo sh -c "echo '1' > /proc/sys/net/bridge/bridge-nf-call-iptables"
#sudo sh -c "echo '1' > /proc/sys/net/ipv4/ip_forward"





echo "################################################################################################"
echo "#### Create Cluster ####"
echo "################################################################################################"
#https://docs.fedoraproject.org/en-US/quick-docs/using-kubernetes-kubeadm/
echo "#### Cluster Setup"
echo "# 1. Host Entries - For HA"
#Modify the /etc/hosts with your text editor of choice. Modify entries for your number of nodes, hostnames and IPs
sudo echo "10.0.0.200   ip-10-0-0-200.ca-central-1.compute.internal 
10.0.0.86    ip-10-0-0-86.ca-central-1.compute.internal 
10.0.0.87    ip-10-0-0-87.ca-central-1.compute.internal 
10.0.0.60    ip-10-0-0-60.ca-central-1.compute.internal 
10.0.0.35    ip-10-0-0-35.ca-central-1.compute.internal 
10.0.0.40    vip-k8s-master "  | sudo tee -a /etc/keepalived/keepalived.conf

echo "# 2. Configure Keepalived - For HA"
# On each master:
sudo groupadd -r keepalived_script
sudo useradd -r -s /sbin/nologin -g keepalived_script -M keepalived_script
sudo sh -c '> /etc/keepalived/keepalived.conf'
# Edit the empty /etc/keepalived/keepalived.conf and put the following information:
sudo echo "global_defs { 
  #notification_email { # if emailing is desired  
  enable_script_security 
  router_id LVS_DEVEL 
  vrrp_skip_check_adv_addr 
  vrrp_garp_interval 0.001 
  vrrp_gna_interval 0.001 
} 
vrrp_script chk_haproxy { 
  script "/usr/bin/killall -0 haproxy" #"/etc/keepalived/check_apiserver.sh" 
  interval 2 
  weight 2 
}
vrrp_instance haproxy-vip { 
  state MASTER 
  priority 100                   # Priority for SLAVES is 100 and SLAVES 99, 98, ... 
  interface ens5                 # Network card 
  virtual_router_id 60 
  advert_int 1 
  authentication { 
    auth_type PASS 
    auth_pass 1111 
  } 
  unicast_src_ip 10.0.0.241      # The IP address of this machine 
  unicast_peer { 
    10.0.0.15                    # The IP address of peer machines 
    10.0.0.109                   # The IP address of peer machines 
  } 
  virtual_ipaddress { 
    10.0.0.40/24                  # The Virtual IP address 
  } 
  track_script { 
    chk_haproxy 
  } 
}"  | sudo tee -a /etc/keepalived/keepalived.conf
#Note: you will need to change the following (see comments in file above for details):
#Virtual IP address
#unicast_src_ip
#unicast_peer
#priority
#State will become BACKUP for master 2 and 3




echo "#3. Configure HAProxy"
#Backup the configuration first:
sudo cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg-org
sudo echo  "#Remove any lines after the default section (likely won’t be anything to remove) and add:
#--------------------------------------------------------------------- 
# apiserver frontend which proxys to the masters 
#--------------------------------------------------------------------- 
frontend apiserver 
    bind *:8443 
    mode tcp 
    option tcplog 
    default_backend apiserver 
#--------------------------------------------------------------------- 
# round robin balancing for apiserver 
#--------------------------------------------------------------------- 
backend apiserver 
    option httpchk GET /healthz 
    http-check expect status 200 
    mode tcp 
    option ssl-hello-chk 
    balance     roundrobin 
        server ip-10-0-0-87.ca-central-1.compute.internal 10.0.0.87:6443 check 
        server ip-10-0-0-86.ca-central-1.compute.internal 10.0.0.86:6443 check 
        server ip-10-0-0-200.ca-central-1.compute.internal 10.0.0.200:6443 check" | sudo tee -a /etc/haproxy/haproxy.cfg

echo "#restart and Enable Keepalived and HAProxy"
sudo systemctl enable keepalived --now
sudo systemctl enable haproxy --now




echo "#Start Cluster"
#sudo systemctl restart docker
#sudo systemctl restart kubelet
sudo systemctl enable kubelet
sudo kubeadm reset

sudo systemctl status docker containerd kubelet firewalld kubeadm

sudo swapoff -a
sudo dnf install ufw
sudo ufw enable
sudo ufw allow 6443/tcp
sudo ufw status
sudo systemctl stop firewalld

kubeadm version
kubectl version --client

sudo kubeadm init --pod-network-cidr=192.168.1.0/16
#sudo kubeadm init --pod-network-cidr=10.244.0.0/16
#sudo kubeadm init --pod-network-cidr=192.168.137.0/16

mkdir -p $HOME/.kube
sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
sudo kubectl taint nodes --all node-role.kubernetes.io/master-
#sudo kubectl taint nodes --all node-role.kubernetes.io/control-plane-
#check cluster
kubectl cluster-info
#To verify that your cluster is working,
kubectl get nodes
kubectl get pods --all-namespaces


echo "################################################################################################"
echo "#### Install Calico ####"
echo "################################################################################################"
# what is Pod Network (Calico) and why we need to install?
# Calico is a networking plugin used in Kubernetes to allow pods (containers) to communicate with each other across different nodes.
# Kubernetes doesn’t provide built-in networking, so we need something like Calico to create a secure and scalable network between pods.
# It sets up routes and rules that let pods talk to each other, and also helps control which pods are allowed to connect using network policies.
# Without installing a pod network like Calico, your Kubernetes cluster won’t be able to run workloads properly because the pods won’t be able to reach each other.
#Install Calico








#####################################################
#   Troubleshooting   "
#####################################################
#1) Reset cluster

#sudo kubeadm reset
#rm -rf .kube/
#sudo rm -rf /etc/kubernetes/
#sudo rm -rf /var/lib/kubelet/
#sudo rm -rf /var/lib/etcd
