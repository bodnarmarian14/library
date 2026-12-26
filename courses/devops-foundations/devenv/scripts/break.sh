#!/usr/bin/env bash
# Plants (or undoes) one real, small fault at a time inside the practice
# container, so the course's exercises are something you actually run and
# diagnose, not just read about.
#
# Usage: break.sh <perm|dns|disk|conn|k8s|final|reset>
set -euo pipefail

APP_DIR=/srv/app
HOSTS_NAME=api.internal
FILL_FILE=/var/log/practice-fill.log
PORT=9000

usage() { echo "Usage: $0 <perm|dns|disk|conn|k8s|final|reset>" >&2; exit 1; }

ensure_app_dir() {
  sudo mkdir -p "$APP_DIR"
  sudo touch "$APP_DIR/cache"
  sudo chown -R student:student "$APP_DIR"
}

fix_hosts() {
  sudo sed -i "/[[:space:]]${HOSTS_NAME}\$/d" /etc/hosts
  echo "127.0.0.1 ${HOSTS_NAME}" | sudo tee -a /etc/hosts >/dev/null
}

case "${1:-}" in
  perm)
    ensure_app_dir
    sudo chown -R root:root "$APP_DIR"
    echo "Planted: $APP_DIR is now owned by root, but the app writes to it as 'student'."
    echo "Try: echo hi > $APP_DIR/cache"
    ;;
  dns)
    sudo sed -i "/[[:space:]]${HOSTS_NAME}\$/d" /etc/hosts
    echo "127.0.0.2 ${HOSTS_NAME}" | sudo tee -a /etc/hosts >/dev/null
    echo "Planted: ${HOSTS_NAME} now resolves to the wrong address (127.0.0.2)."
    echo "Try: curl http://${HOSTS_NAME}:${PORT}/"
    ;;
  disk)
    sudo fallocate -l 2G "$FILL_FILE" 2>/dev/null || sudo dd if=/dev/zero of="$FILL_FILE" bs=1M count=2000 status=none
    echo "Planted: ${FILL_FILE} is eating disk space."
    echo "Try: df -h /var/log"
    ;;
  conn)
    sudo iptables -C INPUT -p tcp --dport "$PORT" -j DROP 2>/dev/null || \
      sudo iptables -A INPUT -p tcp --dport "$PORT" -j DROP
    echo "Planted: incoming connections to port ${PORT} are silently dropped."
    echo "Try: curl -m 3 http://localhost:${PORT}/  (it will time out, not refuse)"
    ;;
  k8s)
    kubectl -n practice delete configmap api-config --ignore-not-found
    echo "Planted: the api-config ConfigMap the Deployment expects is gone."
    echo "Try: kubectl -n practice get pods"
    ;;
  final)
    "$0" perm; "$0" dns; "$0" conn
    echo
    echo "Three faults planted: a permission error, a bad DNS mapping, and a dropped port."
    echo "Find all three before you fix any of them (see Chapter 7's final project)."
    ;;
  reset)
    ensure_app_dir
    fix_hosts
    sudo rm -f "$FILL_FILE"
    sudo iptables -D INPUT -p tcp --dport "$PORT" -j DROP 2>/dev/null || true
    echo "Reset: permissions, DNS, disk and the port rule are back to normal."
    echo "(Kubernetes: reapply manifests with 'kubectl apply -f k8s/' to reset that fault.)"
    ;;
  *)
    usage
    ;;
esac
