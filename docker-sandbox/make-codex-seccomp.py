#!/usr/bin/env python3
"""Generate codex-userns-seccomp.json: Docker's default seccomp profile plus
one rule allowing unprivileged user-namespace creation and the in-namespace
mount syscalls that bubblewrap (Codex CLI's sandbox) needs.

Usage:
    python3 make-codex-seccomp.py [path-to-moby-default.json]
    python3 make-codex-seccomp.py --fetch

If no argument is given, the vendored moby-default-seccomp.json next to this
script is used. --fetch instead downloads the current default profile from the
moby repo (unpinned master; review the result before committing).

Why this is safe(-ish): every syscall added here is still gated by kernel
capability checks. Without CAP_SYS_ADMIN in the *initial* user namespace,
mount/pivot_root/setns etc. all fail with EPERM exactly as before. They only
succeed inside a fresh user namespace (where the process holds capabilities
over that namespace's own resources). The real security delta is that
container processes may now create user namespaces, which exposes more
kernel attack surface (the usual userns trade-off).

Deliberately NOT changed: clone3 keeps its default ENOSYS treatment (libc
falls back to plain clone, which we allow), and no capability-gated rule is
removed — this profile is a strict superset of the default.
"""
import json
import os
import sys
import urllib.request

MOBY_DEFAULT_URL = ("https://raw.githubusercontent.com/moby/moby/master/"
                    "vendor/github.com/moby/profiles/seccomp/default.json")

# What bubblewrap needs, plus the new-mount-API family so future bwrap
# versions keep working. All remain capability-checked by the kernel.
EXTRA_RULE = {
    "names": [
        "clone",        # bwrap forks children with CLONE_NEW* flags
        "unshare",      # userns/mntns/pidns/netns/utsns creation
        "setns",
        "mount",        # bind mounts, fresh proc/tmpfs inside the sandbox
        "umount",
        "umount2",      # detaches the old root after pivot_root
        "pivot_root",
        "sethostname",  # codex passes --hostname with --unshare-uts
        "setdomainname",
        "mount_setattr",  # new mount API (future bwrap versions)
        "move_mount",
        "open_tree",
        "fsopen",
        "fsconfig",
        "fsmount",
        "fspick",
    ],
    "action": "SCMP_ACT_ALLOW",
    "comment": ("codex-bridge: allow unprivileged user namespaces + "
                "in-namespace mounts for bubblewrap; kernel capability "
                "checks still apply in the init namespace"),
}


def main() -> None:
    if len(sys.argv) > 1 and sys.argv[1] == "--fetch":
        print(f"warning: fetching unpinned {MOBY_DEFAULT_URL}", file=sys.stderr)
        with urllib.request.urlopen(MOBY_DEFAULT_URL, timeout=30) as r:
            profile = json.load(r)
    else:
        src = (sys.argv[1] if len(sys.argv) > 1 else
               os.path.join(os.path.dirname(os.path.abspath(__file__)),
                            "moby-default-seccomp.json"))
        with open(src) as f:
            profile = json.load(f)

    # The profile is a deny-by-default allowlist; refuse anything else.
    assert profile.get("defaultAction") == "SCMP_ACT_ERRNO", \
        f"unexpected defaultAction {profile.get('defaultAction')!r}"

    profile["syscalls"].append(EXTRA_RULE)

    out = "codex-userns-seccomp.json"
    with open(out, "w") as f:
        json.dump(profile, f, indent=1)
        f.write("\n")
    print(f"wrote {out} ({len(profile['syscalls'])} syscall rule groups)")


if __name__ == "__main__":
    main()
