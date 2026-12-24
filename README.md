# air-kafka

Local Kafka stack: Zookeeper, two Kafka brokers and Kafka UI, with memory/CPU
limits on every container.

## Quick start

```bash
make up
```

`make up` creates `.env` from `.env.example` on first run, starts the stack,
waits until every container is healthy and then prints all URLs, logins,
`.env` parameters and resource limits. `make info` prints the same summary again.

## Defaults

| What                      | Value                                   |
|---------------------------|-----------------------------------------|
| Kafka UI                  | http://localhost:8888 (admin / admin)   |
| Kafka bootstrap (host)    | `localhost:29092,localhost:29093`       |
| Kafka bootstrap (docker)  | `kafka1:9092,kafka2:9092` on network `air-kafka_banknet` |
| Zookeeper                 | `localhost:2181`                        |
| Topics created on startup | `telegram`, `alert`, `lake` (3 partitions, replication 2) |

Brokers and Zookeeper have no authentication (PLAINTEXT) - local use only.

## Resource limits

Sized for a 64 GB host; the stack is capped at about 10 GB RAM in steady state.
All values live in `.env`.

| Service    | Memory | CPUs | JVM heap |
|------------|--------|------|----------|
| zookeeper  | 1g     | 1.0  | 512m     |
| kafka1     | 4g     | 2.0  | 2g       |
| kafka2     | 4g     | 2.0  | 2g       |
| kafka-ui   | 1g     | 1.0  | 512m     |
| kafka-init | 1g     | 1.0  | one-shot topic creation |

Keep each heap well below its container memory limit (about half for brokers).

## Commands

```bash
make help
```

| Command | Purpose |
|---------|---------|
| `make up` / `make down` / `make restart` | Start / stop / restart (data is kept) |
| `make info` | Print URLs, logins, `.env` parameters, limits |
| `make ps` / `make logs` / `make stats` | Status, logs, live usage vs limits |
| `make topics` | List topics |
| `make produce TOPIC=telegram MSG=hello` | Send one message |
| `make consume TOPIC=telegram` | Read a topic from the beginning |
| `make clean` | Stop and **delete all data volumes** |

## Configuration

Edit `.env` and run `make restart`. To reach the brokers from another machine,
set `HOST_NAME` to this machine's IP or DNS name.
