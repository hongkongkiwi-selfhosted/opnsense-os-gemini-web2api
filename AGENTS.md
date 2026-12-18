# AGENTS.md — OPNsense Gemini Web2API (`os-gemini-web2api`)

## Architecture
- **OPNsense MVC plugin (`src/opnsense/mvc/`):** PHP 8 + Volt + XML model under `OPNsense\GeminiWeb2Api` (General page, RBAC ACL, menu entry, dashboard service registration).
- **Service and templates:** rc.d + syshook startup, configd actions (`geminiweb2api`), template `OPNsense/GeminiWeb2Api` rendering `/etc/rc.conf.d/geminiweb2api` and `/usr/local/etc/gemini-web2api/env`.
- **Scripts (`src/opnsense/scripts/OPNsense/GeminiWeb2Api/`):** prepare/runtime wrapper/log helpers.
- **Daemon:** binary `/usr/local/bin/gemini-web2api` bundled into the package; source lives in `hongkongkiwi-ai-lab/gemini-web2api-go`.

## Commands
```sh
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php
for f in scripts/*.sh src/etc/rc.d/* src/etc/rc.syshook.d/start/* src/opnsense/scripts/OPNsense/GeminiWeb2Api/*.sh; do
  [ -f "$f" ] && sh -n "$f"
done
sh scripts/build-pkg.sh   # on FreeBSD after scripts/build-freebsd.sh
```

## Invariants
- Persist settings in `/conf/config.xml` through `OPNsense\GeminiWeb2Api\General`.
- Never modify core OPNsense files.
- Keep secrets in `/usr/local/etc/gemini-web2api/env` (0600) rendered from config.xml, and keep the daemon running as `_gemini`.
