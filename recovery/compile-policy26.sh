#!/bin/bash
set -euo pipefail
root=$1
host=${PISCES_POLICY_TOOLS:-${2:?missing host tools directory}}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
"$host/checkpolicy" -b -M -C -o "$tmp/recovery.cil" "$root/../../obj/ETC/sepolicy.recovery_intermediates/sepolicy"
# v26 predates the per-ioctl extended permission format. Keep ordinary
# rules, file types, transitions, MLS constraints and filesystem labels.
LC_ALL=C grep -Ev '^\((allowx|auditallowx|dontauditx|neverallowx|permissionx) ' "$tmp/recovery.cil" > "$tmp/v26.cil"
# On this 3.4 kernel genfs rootfs cannot be relabelled. In-memory
# rootfs labels allow first-stage init to transition to init_exec.
sed -i 's|^(genfscon rootfs / (u object_r rootfs ((s0) (s0))))$|(fsuse trans rootfs (u object_r rootfs ((s0) (s0))))|' "$tmp/v26.cil"
grep -q '^(fsuse trans rootfs ' "$tmp/v26.cil"
grep -q '^(fsuse xattr ext4 ' "$tmp/v26.cil"
"$host/secilc" -M true -c 26 -o "$tmp/sepolicy" -f "$tmp/file_contexts" "$tmp/v26.cil"
"$host/checkpolicy" -b -M -c 26 -o /dev/null "$tmp/sepolicy"
install -m 0644 "$tmp/sepolicy" "$root/sepolicy"
(cd "$root" && sed -i '/  sepolicy$/d' ramdisk-files.sha256sum && sha256sum sepolicy >> ramdisk-files.sha256sum)
