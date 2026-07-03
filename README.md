# Local MongoDB + Atlas Search (mongot) dev stack

A single-node MongoDB replica set (`rs0`) with `mongot-community` (Atlas
Search).

For an explanation of how the script and compose file work, see
[MORE.md](./MORE.md).

## Prerequisites

- Podman (`podman compose`) or Docker (`docker compose`)
- `openssl` (used once, to generate the keyfile)

## Run

```sh
sh ./setup.podman.sh
```

That's it. The script generates secrets on first run, starts both containers,
and creates the search user. Safe to re-run.

## Connect

```
mongodb://root:password@localhost:27017/?authSource=admin&directConnection=true&replicaSet=rs0
```

| Endpoint             | Address           |
| -------------------- | ----------------- |
| MongoDB              | `localhost:27017` |
| Mongot gRPC (search) | `localhost:27028` |
| Mongot metrics       | `localhost:9946`  |

## Stop / reset

```sh
podman compose down          # stop, keep data
podman compose down -v       # stop and wipe data (fresh init next setup.sh)
```

## Credentials (local dev only)

| User          | Password   | Role                |
| ------------- | ---------- | ------------------- |
| `root`        | `password` | `root`              |
| `mongot_user` | `password` | `searchCoordinator` |

To change the password, edit `./password` (use `printf`, not `echo`, to avoid a
trailing newline), then `podman compose down -v && sh ./setup.sh`.
