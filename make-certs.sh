#!/bin/sh
mkdir -p certs
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=localhost" -keyout certs/tls.key -out certs/tls.crt
