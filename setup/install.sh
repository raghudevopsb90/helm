#!/bin/bash
# Run as root on the RHEL EC2 instance, the same box as the kind cluster.
#
# Helm is a single binary. It reads your kubeconfig (kind wrote it when the
# cluster was created) and talks to the API server the same way kubectl does.
# We download the tarball from get.helm.sh instead of the get-helm-3 script so
# the version is pinned. Every student gets the same Helm.
set -euo pipefail

HELM_VERSION="v3.20.0"
ARCH="amd64"   # use arm64 on a Graviton instance

workdir="$(mktemp -d)"
trap 'rm -rf "${workdir}"' EXIT

curl -fsSL -o "${workdir}/helm.tgz" \
  "https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz"
tar -xzf "${workdir}/helm.tgz" -C "${workdir}"
install -m 0755 "${workdir}/linux-${ARCH}/helm" /usr/local/bin/helm

helm version
