# Install commands verified in this environment

Environment: Ubuntu 24.04, ARM64 (`aarch64`), running as root, no Docker daemon.

## apt packages

```bash
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq unzip zip jq ripgrep fd-find tmux \
  openssh-client sshpass rsync python3-pip pipx ansible
```

`awscli` has no installation candidate in this image; use the official installer below.

## Node.js CLIs (npm globals)

```bash
npm install -g @anthropic-ai/claude-code opencode-ai bun
claude --version   # 2.1.357 (Claude Code)
bun --version      # 1.5.0
```

## AWS CLI v2 (ARM64)

```bash
curl -sSL -o /tmp/awscli.zip https://awscli.amazonaws.com/awscli-exe-linux-aarch64.zip
cd /tmp && unzip -q -o awscli.zip && ./aws/install --update
aws --version      # aws-cli/2.44.7
```

Use `awscli-exe-linux-x86_64.zip` on x86_64.

## kubectl

```bash
KVER=$(curl -sL https://dl.k8s.io/release/stable.txt)
curl -sSL -o /usr/local/bin/kubectl \
  "https://dl.k8s.io/release/${KVER}/bin/linux/arm64/kubectl"
chmod +x /usr/local/bin/kubectl
```

Use `linux/amd64` on x86_64.

## Terraform

```bash
TV=$(curl -s https://api.releases.hashicorp.com/v1/releases/terraform/latest | jq -r .version)
curl -sSL -o /tmp/tf.zip \
  "https://releases.hashicorp.com/terraform/${TV}/terraform_${TV}_linux_arm64.zip"
unzip -q -o /tmp/tf.zip -d /usr/local/bin
```

## Known limitation

Docker daemon cannot run in this sandbox (no docker socket, restricted
kernel). The CLI alone is not installed because it is useless without a
daemon; deploy Dockerfile/compose on a real server instead.
