# Piped: bind-mounted postgres data (`/var/lib/piped`)

Piped runs as a **rootless** quadlet from the `svc` user's home-manager
(`den.aspects.virtualization.quadlet-rootless`), the same as rmab. PostgreSQL
data lives on a bind mount at **`/var/lib/piped/postgres`**, owned by `svc`;
the `postgres:16-alpine` entrypoint re-chowns it to the image's `postgres`
user inside the container on start.

Run on the server (`anomaly`). The containers run as `svc`, so user units are
managed with `sudo -u svc systemctl --user ...`.

## 0. Back up

```bash
sudo mv /var/lib/piped /var/lib/piped.bak   # if it still exists
```

## 1. Stop old and new units

```bash
# old system quadlets (previous generation)
sudo systemctl stop piped-postgres piped-backend piped-proxy piped-frontend 2>/dev/null || true

# new user units (run as svc)
sudo -u svc systemctl --user stop piped-postgres piped-backend piped-proxy piped-frontend 2>/dev/null || true
```

## 2a. Migrate from the old bind mount

If `/var/lib/piped/postgres` still holds the original data, just hand it to the
service user; the entrypoint fixes the inner ownership:

```bash
sudo mkdir -p /var/lib/piped/postgres
sudo chown -R svc:users /var/lib/piped
```

## 2b. Migrate from the `piped-pgdata` volume

If you already imported the data into the podman volume, export it back:

```bash
sudo -u svc podman volume export piped-pgdata -o /tmp/piped-pgdata.tar

sudo mkdir -p /var/lib/piped/postgres
sudo tar -C /var/lib/piped/postgres -xpf /tmp/piped-pgdata.tar
sudo chown -R svc:users /var/lib/piped
sudo -u svc podman volume rm piped-pgdata   # no longer used
```

## 3. Start and verify

```bash
sudo -u svc systemctl --user start piped-postgres
sudo -u svc systemctl --user start piped-backend piped-proxy piped-frontend

sudo -u svc journalctl --user -u piped-postgres -n 50 --no-pager
sudo -u svc podman exec piped-postgres psql -U piped -d piped -c '\dt'
```

The entrypoint runs `chown -R postgres:postgres` + `chmod 0700` on
`/var/lib/postgresql/data`, so you do **not** need to pre-chown the postgres
subdirectory. If PostgreSQL still reports a wrong-ownership error, use the
mapped UID directly:

```bash
sudo -u svc systemctl --user stop piped-postgres
sudo -u svc podman unshare chown -R 70:70 /var/lib/piped/postgres   # alpine postgres uid/gid
sudo -u svc systemctl --user start piped-postgres
```

## 4. Clean up

```bash
rm -f /tmp/piped-pgdata.tar
sudo rm -rf /var/lib/piped.bak
```

## Notes

- Old and new images are both `postgres:16-alpine`, so no dump/restore is
  needed.
- `systemd-tmpfiles` only creates `/var/lib/piped`; it must **not** manage
  `/var/lib/piped/postgres`. The container entrypoint owns that dir and
  re-chowns it to the container's `postgres` UID on every start; re-asserting
  `svc:users` from tmpfiles would make postgres lose access after a rebuild
  (`could not open file "global/pg_filenode.map": Permission denied`).
- Secrets stay env files on tmpfs (`/run/secrets/rendered`), owned by `svc`.
