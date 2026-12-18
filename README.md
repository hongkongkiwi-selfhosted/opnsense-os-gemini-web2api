# os-gemini-web2api

**Gemini web to OpenAI-compatible and native Gemini API server**, packaged as a native OPNsense plugin.

OPNsense plugin for running gemini-web2api-go on the firewall: self-hosted proxy turning the Gemini web app into OpenAI-compatible, native Gemini and MCP endpoints, with configd service control, config.xml settings, syslog and a bundled FreeBSD binary.

Part of the [`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted) collection. Install via [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages) once a `v*` release is tagged.

## Features

- Native OPNsense service under **Services → Gemini Web2API**, persisted in `/conf/config.xml` with RBAC ACLs.
- Bundled FreeBSD amd64 `gemini-web2api` binary, configd start/stop/restart, syslog/rotating log file and boot syshook.
- Runs as the unprivileged `_gemini` user with state under `/var/db/gemini-web2api` and secrets rendered to a `0600` env file.

## Settings

| Setting | Default | Notes |
| --- | --- | --- |
| **Enabled** | `0` | Enable the Gemini web2api server. |
| **Port** | `8083` | TCP port for the API and admin panel. Default is 8083. |
| **Admin Token** | `` | Admin panel login token. Strongly recommended when the server is reachable from the LAN. |
| **API Key** | `` | Optional locked API key for /v1/* requests (overrides the key managed in the admin panel). |
| **Database Path** | `/var/db/gemini-web2api/gemini.db` | SQLite database path for cookies, proxies, stats and settings. |

## Install

### Via `opnsense-packages`

```sh
fetch -o /tmp/bootstrap.sh https://github.com/hongkongkiwi-selfhosted/opnsense-packages/releases/latest/download/bootstrap.sh && sh /tmp/bootstrap.sh
pkg install -y os-gemini-web2api
```

Then open **Services → Gemini Web2API** and click **Save** to apply.

### From a GitHub release `.pkg`

```sh
pkg add -f os-gemini-web2api-<version>.pkg
```

### 1-line installer

```sh
fetch -o - https://raw.githubusercontent.com/hongkongkiwi-selfhosted/opnsense-os-gemini-web2api/main/scripts/install.sh | sh
```

### Build from source

```sh
sh scripts/build-freebsd.sh   # on FreeBSD (or in the CI FreeBSD VM)
sh scripts/build-pkg.sh
```

## Development

```sh
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php
sh scripts/deploy.sh root@192.168.30.1
```

## TrueNAS / Docker

Also packaged as a TrueNAS SCALE app in [`truenas-packages`](https://github.com/hongkongkiwi-selfhosted/truenas-packages/tree/main/apps/gemini-web2api).

## Related OPNsense Plugins

- [`os-cliproxyapi`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi) — AI API gateway plugin
- [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages) — unified OPNsense package repository
- [`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted) — organization home

## License

BSD-2-Clause plugin packaging (`LICENSE`). Upstream source: [`hongkongkiwi-ai-lab/gemini-web2api-go`](https://github.com/hongkongkiwi-ai-lab/gemini-web2api-go).
