#!/usr/bin/env bash
# Prints URLs, logins, .env parameters and resource limits of the running stack.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "No .env found - run 'make up' (or 'make env') first." >&2
  exit 1
fi
set -a; . ./.env; set +a

line() { printf '%s\n' "======================================================================"; }
row()  { printf '  %-22s %s\n' "$1" "$2"; }

line
echo " air-kafka is up"
line
echo
echo "URLs"
row "Kafka UI"              "http://${HOST_NAME}:${KAFKA_UI_HOST_PORT}"
row "Kafka bootstrap (host)" "${HOST_NAME}:${KAFKA1_HOST_PORT},${HOST_NAME}:${KAFKA2_HOST_PORT}"
row "Kafka bootstrap (docker)" "kafka1:9092,kafka2:9092   (network: air-kafka_banknet)"
row "Zookeeper"             "${HOST_NAME}:${ZOOKEEPER_HOST_PORT}"
echo
echo "Logins"
row "Kafka UI"              "user: ${KAFKA_UI_USER}   password: ${KAFKA_UI_PASSWORD}"
row "Kafka brokers"         "no auth (PLAINTEXT)"
row "Zookeeper"             "no auth"
echo
echo "Topics"
row "Created on startup"    "${KAFKA_TOPICS}  (partitions: ${KAFKA_TOPIC_PARTITIONS}, replication: ${KAFKA_REPLICATION_FACTOR})"
echo
echo "Resource limits"
printf '  %-12s %-10s %-8s %s\n' "SERVICE" "MEMORY" "CPUS" "JVM HEAP"
printf '  %-12s %-10s %-8s %s\n' "zookeeper" "${ZOOKEEPER_MEM_LIMIT}" "${ZOOKEEPER_CPUS}" "${ZOOKEEPER_HEAP}"
printf '  %-12s %-10s %-8s %s\n' "kafka1"    "${KAFKA_MEM_LIMIT}"     "${KAFKA_CPUS}"     "${KAFKA_HEAP}"
printf '  %-12s %-10s %-8s %s\n' "kafka2"    "${KAFKA_MEM_LIMIT}"     "${KAFKA_CPUS}"     "${KAFKA_HEAP}"
printf '  %-12s %-10s %-8s %s\n' "kafka-ui"  "${KAFKA_UI_MEM_LIMIT}"  "${KAFKA_UI_CPUS}"  "${KAFKA_UI_HEAP}"
printf '  %-12s %-10s %-8s %s\n' "kafka-init" "${KAFKA_INIT_MEM_LIMIT}" "${KAFKA_INIT_CPUS}" "- (one-shot)"
echo
echo ".env parameters"
grep -Ev '^\s*(#|$)' .env | sed 's/^/  /'
echo
echo "Containers"
docker compose ps --all --format 'table {{.Name}}\t{{.Status}}\t{{.Ports}}' | sed 's/^/  /'
echo
echo "Quick test"
echo "  make produce TOPIC=telegram MSG=hello"
echo "  make consume TOPIC=telegram"
echo "  make help      # all commands"
line
