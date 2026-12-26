#!/usr/bin/env bash
# Client-side homelab access from a laptop.
#   hosts       write *.lab.hiteshp.in entries into /etc/hosts (needs sudo)
#   kubeconfig  copy the k3s kubeconfig from the homelab node to ~/.kube/homelab.yaml
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

HOMELAB_IP="${HOMELAB_IP:-192.168.29.200}"     # Traefik LoadBalancer (MetalLB)
HOMELAB_NODE="${HOMELAB_NODE:-hitesh@192.168.29.146}"
HOSTS_FILE="/etc/hosts"
BEGIN_MARK="# >>> dotfiles homelab >>>"
END_MARK="# <<< dotfiles homelab <<<"

write_hosts() {
  local block tmp
  block="$BEGIN_MARK"$'\n'
  while IFS= read -r host; do
    [[ -z "$host" || "$host" == \#* ]] && continue
    block+="$HOMELAB_IP  $host"$'\n'
  done < "$DOTFILES_DIR/config/homelab/hosts"
  block+="$END_MARK"

  tmp="$(mktemp)"
  # Drop any previous dotfiles block, then append the fresh one.
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" '$0==b{skip=1} !skip{print} $0==e{skip=0}' "$HOSTS_FILE" > "$tmp"
  printf '%s\n' "$block" >> "$tmp"
  sudo cp "$HOSTS_FILE" "$HOSTS_FILE.pre-dotfiles"
  sudo cp "$tmp" "$HOSTS_FILE"
  rm -f "$tmp"
  echo "Wrote homelab block to $HOSTS_FILE (IP $HOMELAB_IP). Backup: $HOSTS_FILE.pre-dotfiles"
  echo "Note: entries for these hosts outside the block are left in place; remove duplicates by hand."
}

fetch_kubeconfig() {
  local dest="$HOME/.kube/homelab.yaml" node_ip="${HOMELAB_NODE#*@}" tmp
  mkdir -p "$HOME/.kube"
  tmp="$(mktemp)"
  scp -q "$HOMELAB_NODE:.kube/config" "$tmp"
  # k3s writes 127.0.0.1 as the API server; point it at the node instead.
  sed "s#https://127.0.0.1:6443#https://$node_ip:6443#" "$tmp" > "$dest"
  rm -f "$tmp"
  chmod 600 "$dest"
  echo "Saved $dest — use: kubectl --kubeconfig ~/.kube/homelab.yaml get nodes  (alias: kh)"
}

case "${1:-}" in
  hosts) write_hosts ;;
  kubeconfig) fetch_kubeconfig ;;
  *) echo "usage: $0 hosts|kubeconfig" >&2; exit 1 ;;
esac
