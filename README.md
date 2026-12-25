# All-Web-Vuln-Env

One local training environment for 13 intentionally vulnerable web applications. The project provides a single setup and suite-level start command while allowing each upstream application to keep its supported Docker Compose configuration.

> These applications are intentionally vulnerable. Run them only on a machine and network you control. All host-published ports are bound to loopback in the integrated configuration. Do not make the services reachable from an untrusted network.

## Quick start

Requirements: Git, Docker Engine with Docker Compose v2.24 or newer, and GNU Make.

```sh
git clone https://github.com/Abinav3ac/All-Web-Vuln-Env.git
cd All-Web-Vuln-Env
make up-all
```

`make up-all` fetches the four upstream source projects into `labs/` if needed, starts the nine services in the root Compose project, then starts crAPI, PyGoat, VulnerableApp, and DVWS using their own Compose files. The first start downloads several large images and may build containers, so allow time and disk space.

The upstream projects are shallow clones created by `make init`; this repository does not use Git submodules. That keeps a normal clone functional and avoids the previous `.gitmodules` entries that had no corresponding submodule gitlinks. The root Compose project and each upstream Compose project have independent lifecycle and volume naming.

## Labs and default URLs

All root-project host bindings use `127.0.0.1`. These are the root project's current defaults; upstream projects may use their own documented ports.

| Lab | URL | Compose source |
|---|---|---|
| OWASP Juice Shop | http://127.0.0.1:3010 | `docker-compose.yml` |
| DVWA | http://127.0.0.1:8080 | `docker-compose.yml` |
| bWAPP | http://127.0.0.1:8081 | `docker-compose.yml` |
| OWASP Mutillidae II | http://127.0.0.1:8082 | `docker-compose.yml` |
| OWASP NodeGoat | http://127.0.0.1:4000 | `docker-compose.yml` |
| DVNA | http://127.0.0.1:9090 | `docker-compose.yml` |
| DVGA | http://127.0.0.1:5013 | `docker-compose.yml` |
| Broken Crystals | http://127.0.0.1:8092 | `docker-compose.yml` |
| Hackazon | http://127.0.0.1:8086 | `docker-compose.yml` |
| OWASP crAPI | http://127.0.0.1:8888 | `labs/crapi/deploy/docker/docker-compose.yml` |
| OWASP PyGoat | http://127.0.0.1:8000 | `labs/pygoat/docker-compose.yml` |
| OWASP VulnerableApp | http://127.0.0.1:8085 | upstream Compose + local port override |
| DVWS | http://127.0.0.1:8087 | `labs/dvws-node/docker-compose.yml` |

PyGoat's lab routes go through Traefik on `http://lvh.me` (port 80); its dashboard is on `http://127.0.0.1:18080`. The main PyGoat app remains on port 8000. VulnerableApp publishes MongoDB on `127.0.0.1:27018`, Ollama on `127.0.0.1:11435`, and Mailpit on `127.0.0.1:8026` to avoid host-port collisions.

## Commands

```sh
make init             # Fetch the four upstream Compose projects
make up-all           # Start all 13 labs
make up               # Start the root Compose project, excluding Hackazon
make up-legacy        # Start Hackazon and its database
make down-all         # Stop the complete suite
make down             # Stop only the root Compose project
make ps               # Show root-project containers
make check            # HTTP liveness checks; labs not started are reported as skipped
make check-strict     # Fail when any lab endpoint is unavailable
make update           # Fast-forward upstream checkouts and pull all suite images
make clean            # Stop all projects and delete their volumes/data
```

For a full image refresh after clearing the suite's containers and data:

```sh
make clean
docker image prune -a
make up-all
```

`docker image prune -a` removes every unused image on the Docker host, including images belonging to other projects. The suite will download its images again, including the large VulnerableApp Ollama image and models.

Each independent upstream stack can also be controlled separately with `make crapi`, `make pygoat`, `make vulnerableapp`, or `make dvws` and the matching `-down` target. These commands still use Docker Compose; they do not install or run the applications directly on the host.

To start one root service, run `make lab LAB=dvwa`. For a stack with dependencies, use its service names from `docker-compose.yml` (for example, `make lab LAB="mutillidae mutillidae-db mutillidae-ldap"`).

## Updates

`make update` runs `git pull --ff-only` inside each of the four upstream checkouts and pulls the images used by all five Compose projects. Review upstream changes before training. NodeGoat is built from the commit in `NODEGOAT_REF` in `.env`; update that SHA deliberately and rebuild with `docker compose build --no-cache nodegoat` when you want to move NodeGoat forward. VulnerableApp's Ollama/model services can require substantial disk and download time; they provide its LLM security exercises.

Pull requests and the weekly GitHub Actions workflow fetch the current upstream Compose projects, validate their integrated configurations, and check root-project liveness. The weekly workflow opens an issue when validation fails; it does not auto-merge changes. Image tags such as `latest` can move; for repeatable training sessions, pin verified image digests in `docker-compose.yml` or use a verified immutable tag.

## Layout

```text
All-Web-Vuln-Env/
├── docker-compose.yml          # Nine apps/stacks in the shared project
├── Makefile                    # Suite-wide and per-lab Compose commands
├── .env.example                # Image tags and NodeGoat source pin
├── compose-overrides/          # Loopback bindings and conflict-free ports
├── labs/
│   ├── nodegoat/Dockerfile     # Builds NodeGoat from its pinned upstream commit
│   ├── crapi/                  # Fetched by make init
│   ├── pygoat/                 # Fetched by make init
│   ├── vulnerableapp/          # Fetched by make init
│   └── dvws-node/              # Fetched by make init
├── scripts/init-labs.sh        # Fetches missing upstream Compose projects
└── scripts/smoke-test.sh       # Checks HTTP liveness
```

The upstream stacks stay separate because they define their own service dependencies, networks, and lifecycle. This wrapper coordinates them with one command without copying or silently forking their Compose definitions. Local Compose overrides bind PyGoat and VulnerableApp to loopback and give VulnerableApp distinct host ports. DVWS uses its supported `EXPRESS_JS_PORT` setting to avoid port 80.

## Troubleshooting

- **Port already in use:** stop the process or container that owns the port, or edit that lab's published port in its Compose configuration. Never change an intentionally vulnerable lab to a public interface.
- **A lab does not start:** check that lab's own logs with `docker compose logs -f` from its directory. `make logs` shows only the root project.
- **PyGoat build times out while installing wheels:** rerun `make up-all`. The setup step patches PyGoat's Dockerfile to install the main app's runtime wheels offline. It leaves Black and pre-commit out of the runtime image, and Pillow remains in PyGoat's separate vulnerable Pillow lab image.
- **Missing upstream Compose file:** run `make init` again and check the clone output. If an upstream repository changed its file layout, update the corresponding path in `scripts/init-labs.sh` and the Makefile.
- **Remove a lab's stored state:** `make clean` deletes volumes for all projects. This also removes databases and training progress.

## Acknowledgments and licenses

This repository wraps projects maintained by their respective owners: OWASP Juice Shop, crAPI, Mutillidae II, NodeGoat, PyGoat, VulnerableApp, DVWA, DVWS, DVNA, DVGA, bWAPP, Hackazon, and Broken Crystals. Each application and image retains its upstream license and terms. Review those licenses before redistribution or hosted use.
