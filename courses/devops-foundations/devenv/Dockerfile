# Practice box for the "DevOps Foundations" course.
# Ubuntu + common Linux/networking/troubleshooting tools, the Docker CLI
# (talking to the host engine over a mounted socket), kubectl + kind,
# and supervisord standing in for systemd (which doesn't run cleanly
# as PID 1 in a plain container).
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    sudo curl wget vim nano less man-db \
    iproute2 iputils-ping net-tools dnsutils traceroute tcpdump nmap netcat-openbsd socat \
    iptables \
    htop strace lsof procps psmisc sysstat \
    supervisor \
    git jq ripgrep fzf \
    ca-certificates gnupg lsb-release \
    python3 python3-pip python3-venv \
    openssh-client \
  && rm -rf /var/lib/apt/lists/*

# Docker CLI only — it talks to the host's engine via the mounted
# /var/run/docker.sock (docker-outside-of-docker), so containers you
# start from here are siblings, not nested.
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc && \
    chmod a+r /etc/apt/keyrings/docker.asc && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" \
      > /etc/apt/sources.list.d/docker.list && \
    apt-get update && apt-get install -y --no-install-recommends docker-ce-cli docker-compose-plugin && \
    rm -rf /var/lib/apt/lists/*

# kubectl
RUN curl -fsSL -o /usr/local/bin/kubectl \
      "https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/$(dpkg --print-architecture)/kubectl" \
  && chmod +x /usr/local/bin/kubectl

# kind — runs a small Kubernetes cluster as sibling Docker containers,
# used for the Kubernetes chapter's exercises.
RUN arch="$(dpkg --print-architecture)" && \
    curl -fsSL -o /usr/local/bin/kind "https://kind.sigs.k8s.io/dl/v0.24.0/kind-linux-${arch}" && \
    chmod +x /usr/local/bin/kind

RUN useradd -m -s /bin/bash -G sudo student \
  && echo "student ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/student

COPY supervisor/practice.conf /etc/supervisor/conf.d/practice.conf
COPY supervisor/toyapp.py /usr/local/share/practice/toyapp.py
COPY scripts/break.sh /usr/local/bin/break.sh
RUN chmod +x /usr/local/bin/break.sh

WORKDIR /workspace
USER student
CMD ["sudo", "/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/supervisord.conf"]
