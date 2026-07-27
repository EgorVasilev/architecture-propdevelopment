#!/bin/bash
set -e

# 1. Configuration variables
USERNAME=$1
GROUP=$2
MINIKUBE_CA_DIR="$HOME/.minikube"
OUTPUT_DIR="./${USERNAME}-certs"

mkdir -p "$OUTPUT_DIR"

echo "Generating private key for ${USERNAME}..."
openssl genrsa -out "${OUTPUT_DIR}/${USERNAME}.key" 2048

echo "Creating Certificate Signing Request (CSR)..."
# CN is the Username, O is the Group used for RBAC
openssl req -new -key "${OUTPUT_DIR}/${USERNAME}.key" \
  -out "${OUTPUT_DIR}/${USERNAME}.csr" \
  -subj "/CN=${USERNAME}/O=${GROUP}"

echo "Signing certificate with Minikube CA..."
openssl x509 -req -in "${OUTPUT_DIR}/${USERNAME}.csr" \
  -CA "${MINIKUBE_CA_DIR}/ca.crt" \
  -CAkey "${MINIKUBE_CA_DIR}/ca.key" \
  -CAcreateserial \
  -out "${OUTPUT_DIR}/${USERNAME}.crt" \
  -days 365

echo "Extracting Minikube Cluster Details..."
CLUSTER_NAME=$(kubectl config view -o jsonpath='{.clusters[0].name}')
SERVER_URL=$(kubectl config view -o jsonpath='{.clusters[0].cluster.server}')
USER_KUBECONFIG="${OUTPUT_DIR}/${USERNAME}.kubeconfig"

echo "Building standalone kubeconfig for ${USERNAME}..."
# Set up cluster link
kubectl config set-cluster "$CLUSTER_NAME" \
  --server="$SERVER_URL" \
  --certificate-authority="${MINIKUBE_CA_DIR}/ca.crt" \
  --embed-certs=true \
  --kubeconfig="$USER_KUBECONFIG"

# Set up user credentials
kubectl config set-credentials "$USERNAME" \
  --client-certificate="${OUTPUT_DIR}/${USERNAME}.crt" \
  --client-key="${OUTPUT_DIR}/${USERNAME}.key" \
  --embed-certs=true \
  --kubeconfig="$USER_KUBECONFIG"

# Combine into a context
kubectl config set-context "${USERNAME}-context" \
  --cluster="$CLUSTER_NAME" \
  --user="$USERNAME" \
  --kubeconfig="$USER_KUBECONFIG"

# Set default context
kubectl config use-context "${USERNAME}-context" --kubeconfig="$USER_KUBECONFIG"

echo "--------------------------------------------------------"
echo "Success! User created."
echo "Certificates and kubeconfig saved to: ${OUTPUT_DIR}"
echo "Provide the user with: ${OUTPUT_DIR}/${USERNAME}.kubeconfig"
echo "--------------------------------------------------------"