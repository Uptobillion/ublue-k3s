FROM ghcr.io/ublue-os/ucore-minimal:stable

# 指定要打包的 K3s 版本（后续升级 K3s 只需改这里并重新构建镜像）
ARG K3S_VERSION="v1.31.4+k3s1"

# 1. 添加 Rancher K3s CoreOS 仓库并安装 SELinux 策略与存储依赖
RUN cat <<'EOF' > /etc/yum.repos.d/rancher-k3s-common.repo
[rancher-k3s-common-stable]
name=Rancher K3s Common (stable)
baseurl=https://rpm.rancher.io/k3s/stable/common/coreos/noarch
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://rpm.rancher.io/public.key
EOF

RUN dnf -y install \
    k3s-selinux \
    iscsi-initiator-utils \
    nfs-utils \
    && dnf clean all

# 2. 下载 K3s 二进制到 /usr/bin（确保随系统镜像原子更新）
RUN K3S_URL_VERSION=$(echo "${K3S_VERSION}" | sed 's/+/%2B/g') && \
    curl -fSL "https://github.com/k3s-io/k3s/releases/download/${K3S_URL_VERSION}/k3s" -o /usr/bin/k3s && \
    chmod 0755 /usr/bin/k3s && \
    ln -sf /usr/bin/k3s /usr/bin/kubectl && \
    ln -sf /usr/bin/k3s /usr/bin/crictl && \
    ln -sf /usr/bin/k3s /usr/bin/ctr

# 3. 写入内核模块与 sysctl 参数
RUN cat <<'EOF' > /usr/lib/modules-load.d/90-k3s.conf
overlay
br_netfilter
EOF

RUN cat <<'EOF' > /usr/lib/sysctl.d/90-k3s.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

# 4. 复制自定义 systemd 服务文件并默认启用
COPY system_files/usr/lib/systemd/system/k3s.service /usr/lib/systemd/system/k3s.service
COPY system_files/usr/lib/systemd/system/k3s-agent.service /usr/lib/systemd/system/k3s-agent.service

RUN systemctl enable k3s.service k3s-agent.service iscsid.service
