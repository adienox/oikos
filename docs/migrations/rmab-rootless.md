# ReadMeABook (rmab): migrate to rootless home-manager quadlet

RMAB runs as a **rootless** quadlet from the `svc` user's home-manager
(`den.aspects.virtualization.quadlet-rootless`). The old rootful container used
a dedicated `readmeabook` user (`uid 2001`) and group `media` (`gid 2000`).

New model:

- Container runs rootless, so container root maps to host user `svc`.
- `PUID=0` / `PGID=0` make the image's remap land on that host user without
  needing a build-time UID.
- `media` is still shared with audiobookshelf via setgid directories and
  `UMASK=002`.
- Data stays on the same bind mounts under `/var/lib/readmeabook`.

The image's internal PostgreSQL keeps UID 102 and is remapped to a subuid; its
data directory is re-chowned by the container entrypoint on start.

The containers run as `svc`, so user units are managed with
`sudo -u svc systemctl --user ...`.

## 0. Back up

```bash
sudo mv /var/lib/readmeabook /var/lib/readmeabook.bak
```

## 1. Stop the old system unit

```bash
sudo systemctl stop readmeabook
sudo -u svc podman rm -f readmeabook 2>/dev/null || true
```

## 2. Fix host ownership for the rootless user

The old files are owned by `readmeabook:media` (`2001:2000`). Re-own the
**entrypoint-managed** dirs to `svc:users` — host GID `2000` (media) is not
mapped into the rootless userns, so the container's `chown -R postgres:postgres`
would fail with `EPERM` otherwise. Keep `downloads`/`media` on the media group
(the entrypoint does not touch them, and audiobookshelf reads through it):

```bash
sudo chown -R svc:users \
  /var/lib/readmeabook/config \
  /var/lib/readmeabook/cache \
  /var/lib/readmeabook/redis \
  /var/lib/readmeabook/pgdata

sudo chown -R svc:media \
  /var/lib/readmeabook/downloads \
  /var/lib/readmeabook/media
```

The setgid bits on `downloads/` and `media/` are what keep new files in the
`media` group; `systemd-tmpfiles` re-applies them on activation.

## 3. Deploy and start

```bash
# after the new generation is active (home-manager switch / nixos-rebuild switch)
sudo -u svc systemctl --user start readmeabook
sudo -u svc journalctl --user -u readmeabook -f
```

The entrypoint will:

- `chown` `/app/config`, `/app/cache`, `/var/lib/redis` to `PUID:PGID` (svc),
- `chown` `/var/lib/postgresql/data` to `postgres` (uid 102) with svc's group,
- start PostgreSQL → Redis → the app under supervisord.

If PostgreSQL reports a wrong-ownership error, fix the mapped ownership
(inside the rootless userns, uid `102` maps to a subuid and gid `0` maps to
host gid 100):

```bash
sudo -u svc systemctl --user stop readmeabook
sudo -u svc podman unshare chown -R 102:0 /var/lib/readmeabook/pgdata
sudo -u svc systemctl --user start readmeabook
```

## 4. Verify

```bash
sudo -u svc podman exec readmeabook curl -fsS http://localhost:3030/api/health
sudo -u svc journalctl --user -u readmeabook -n 100 --no-pager
```

## 5. Clean up

```bash
sudo rm -rf /var/lib/readmeabook.bak
```

## Notes

- `users.users.readmeabook` is gone. Only `media` group + audiobookshelf's
  membership remain.
- `svc` joins `media` via `provides.to-users.user.extraGroups`, so it can read
  files audiobookshelf creates.
- `downloads/` and `media/` are `2775 svc:media`; the setgid bit supplies the
  shared group for new files. `config/cache/redis/pgdata` are `svc:users`
  because the entrypoint re-chowns them and GID 2000 is not mapped rootless.
- `PUID=0`/`PGID=0` means the app runs as container root, which is the host
  user `svc` inside the rootless userns. It is not privileged on the host.
