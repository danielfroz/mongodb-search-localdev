#!/bin/sh
set -e

cd "$(dirname "$0")"

CONTAINER=mongod-community
URI="mongodb://localhost:27017/admin?authSource=admin"

# Replica set internal auth keyfile (generated once).
if [ ! -f ./keyfile ]; then
  openssl rand -base64 756 > ./keyfile
  chmod 400 ./keyfile
  echo "keyfile generated"
fi

# Single password file used by:
#  - mongod root user  (via MONGODB_INITDB_ROOT_PASSWORD_FILE in docker-compose.yml)
#  - mongot_user       (created below)
#  - mongot itself     (via passwordFile in mongot.conf)
if [ ! -f ./password ]; then
  printf 'password' > ./password
  chmod 400 ./password
  echo "password file generated"
fi
PASSWORD=$(cat ./password)

podman compose up -d

echo "Waiting for ${CONTAINER} to accept authenticated connections..."
for i in $(seq 1 24); do
  if podman exec "${CONTAINER}" mongosh "${URI}" -u root -p "${PASSWORD}" --quiet \
       --eval 'db.runCommand({ping:1}).ok' 2>/dev/null | tail -1 | grep -q '^1$'; then
    echo "mongod is ready"
    break
  fi
  printf '.'
  sleep 5
done
echo

podman exec -e MONGOT_PASSWORD="${PASSWORD}" "${CONTAINER}" \
  mongosh "${URI}" -u root -p "${PASSWORD}" --quiet --eval '
    const pwd = process.env.MONGOT_PASSWORD;
    try {
      db.createUser({ user: "mongot_user", pwd, roles: ["searchCoordinator"] });
      print("mongot_user created");
    } catch (e) {
      if (e.codeName === "DuplicateKey" || /already exists/i.test(e.message)) {
        print("mongot_user already exists — skipping");
      } else {
        throw e;
      }
    }
  '

echo "Setup complete."
