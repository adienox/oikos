# ssh user used by `deploy`. Override with the REMOTE_USER env var.
remote_user := env_var_or_default("REMOTE_USER", "nox")

# list all recipes
_default:
    @just --list

# rebuild NixOS and switch
update:
    @just _diff
    @nh os switch .

# pull updates from git and update
pull:
    @echo "Pulling changes from git…"
    @git pull
    @nh os switch .

# build locally and deploy to a remote host (e.g. `just deploy anomaly`)
deploy host:
    @just _diff
    @nh os switch .#{{ host }} --build-host {{ remote_user }}@{{ host }} --target-host {{ remote_user }}@{{ host }} -e 'empty-password'

# Fetch a day's report from anomaly
report date=`date +%F`:
    #!/usr/bin/env bash
    set -euo pipefail

    host="anomaly"
    src_dir="/var/lib/cache-builder/reports"
    dest_dir="${TMPDIR:-/tmp}/cache-builder-reports"

    src="$src_dir/axiom-{{date}}.diff"
    dest="$dest_dir/axiom-{{date}}.diff"

    mkdir -p "$dest_dir"

    if [[ ! -e "$dest" ]]; then
        scp -q "$host:$src" "$dest"
    fi

    cat "$dest"

vm host:
    @nixos-rebuild build-vm -F .#{{ host }}

# rebuild NixOS for next boot
update-at-boot:
    @just _diff
    @nh os boot
    @git add --all
    @gen=$(nixos-rebuild list-generations | awk '/True/ {print $1}');\
    just _commit "nixos-rebuild: generation $gen"

# diff and commit flake.lock
_git-flake:
    @git add flake.lock
    @just _commit "chore: update flake.lock"

# update flake inputs
flake:
    @echo "Updating flake inputs…"
    @tack update
    @just _git-flake

# update a single input
single-flake input:
    @echo "Updating {{ input }}…"
    @tack update {{ input }}
    @just _git-flake

# update (flake/system) → switch → commit
all:
    @just _diff
    @just flake
    @just update

# show diff of uncommitted changes in dir
_diff:
    #!/usr/bin/env bash
    if [ -n "$INSIDE_EMACS" ]; then
        exit
    fi

    git diff

# git commit
_commit msg:
    #!/usr/bin/env bash
    set -e
    echo "Committing: {{ msg }}"
    git commit -q -m "{{ msg }}" 2>/dev/null || true

# nh clean
clean:
    nh clean all --no-direnv --optimise -a

search package:
    nh search --limit 5 {{ package }}

# check the flake without building
check:
    nix flake check
