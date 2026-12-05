# Deploy and operations checklist

Load for deploy, CI, hosting, backups or monitoring.

- Reuse what exists; choose the simplest, most boring setup that meets the need.
- Everything as text in the repo: idempotent scripts and config templates with placeholders, never secrets, hostnames or IPs.
- Harden by default: no extra inbound ports, key-only SSH, automatic security updates, least-privilege service users.
- A backup counts only with a tested restore.
- Plan for failure: reboot, full disk, failed deploy, leaked secret, provider outage.
- Verify locally what you can (`bash -n`, `shellcheck`, config validation). Never create accounts or run commands against real infrastructure: hand the user exact commands, each with a check and a rollback.
