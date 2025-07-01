#!/bin/bash
set -e

# Fixes an error on patroni replicas where the directory has too-lenient permissions.
chmod 0750 /var/lib/postgresql/data

exec patroni
