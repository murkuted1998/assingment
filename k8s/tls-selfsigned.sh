#!/usr/bin/env bash
set -euo pipefail


DOMAIN=${1:-wisecow.example.com}
SECRET=${2:-wisecow-tls}
NAMESPACE=${3:-default}


openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
	-subj "/CN=${DOMAIN}/O=${DOMAIN}" \
	-keyout ${DOMAIN}.key -out ${DOMAIN}.crt


kubectl create secret tls ${SECRET} --cert=${DOMAIN}.crt --key=${DOMAIN}.key -n ${NAMESPACE}


echo "Created secret ${SECRET} in namespace ${NAMESPACE} for domain ${DOMAIN}."
