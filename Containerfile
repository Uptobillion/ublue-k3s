FROM ghcr.io/ublue-os/ucore-minimal:stable
# 添加 Rancher k3s-selinux 仓库（coreos 通道适配 Fedora Atomic/CoreOS）
RUN cat <<EOF > /etc/yum.repos.d/rancher-k3s-common.repo
[rancher-k3s-common-stable]
name=Rancher K3s Common (stable)
baseurl=https://rpm.rancher.io/k3s/stable/common/coreos/noarch
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://rpm.rancher.io/public.key
EOF

# 安装 k3s-selinux（通常基础镜像已含 container-selinux，这里一并确保依赖完整）
RUN dnf install -y k3s-selinux && \
    dnf clean all
