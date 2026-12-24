# All-Web-Vuln-Env

A single-clone consolidation of 13 intentionally-vulnerable web applications
for authorized security training, CTF prep, and tool validation.

> **Authorization / safety notice.** Every application in this repository is
> deliberately insecure by design. Nothing here is hardened, patched, or
> safe to expose beyond a trusted, isolated host. All ports are bound to
> `127.0.0.1` only. Do not change those bindings to `0.0.0.0` or publish
> these services on a network that includes untrusted users, and do not run
> this on infrastructure that is internet-reachable. Use only in
> environments you are authorized to operate (a lab VM, an isolated CTF
> range, a segmented training network).

## Architecture, and why it's split this way

Thirteen "vulnerable app" projects are not thirteen interchangeable Docker
images. Some ship as a single, self-contained image (DVWA, bWAPP). Some are
a fixed two- or three-container stack (NodeGoat, Mutillidae, Broken
Crystals). And four of them ship their **own** multi-service
`docker-compose` stack that builds from source and runs its own internal
orchestration - a reverse proxy, a service mesh, or containers it spins up
dynamically at runtime:

| Lab | Why it can't be flattened into one compose file |
|---|---|
| OWASP crAPI | 4+ microservices (identity/community/workshop/gateway) + Postgres + Mongo, started with `--compatibility` and its own `VERSION` pinning scheme |
| OWASP PyGoat (current, v3) | Runs its own **Traefik** instance and builds a separate image **per lab exercise** on first start (can take 10+ minutes); needs ports 80/8000/8080 for itself |
| OWASP VulnerableApp | Ships `facade` + `jsp` + `php` backend containers behind its own reverse proxy on port 80 |
| DVWS-node | No published image - builds from source against MongoDB + MySQL, with its own TLS variant compose overlay |

Forcing these into the shared `docker-compose.yml` would mean renaming their
internal services to dodge collisions, which breaks every time upstream
changes their compose file - silent drift is worse than an extra `make`
target. So the project is split in two:

```
All-Web-Vuln-Env/
├── docker-compose.yml        # 9 labs that fit one shared compose project
├── Makefile                  # single entrypoint for everything, including labs/
├── .env                      # committed defaults: COMPOSE_PROFILES=all, pinned tags
├── .env.example              # reference copy / reset target for .env
├── labs/
│   ├── nodegoat/Dockerfile   # NOT a submodule - clones NodeGoat at build time (pinned commit)
│   ├── crapi/                # git submodule -> OWASP/crAPI, ITS OWN compose lifecycle
│   ├── pygoat/                # git submodule -> adeyosemanputra/pygoat (v3, Traefik-based)
│   ├── vulnerableapp/        # git submodule -> SasanLabs/VulnerableApp
│   └── dvws-node/            # git submodule -> snoopysecurity/dvws-node
├── scripts/
│   └── smoke-test.sh         # HTTP liveness check across every lab
└── .github/workflows/
    ├── ci.yml                # validates compose syntax on every PR
    └── update-check.yml      # weekly: moves submodules forward, re-pulls images, smoke-tests, opens an issue
```

`nodegoat` is in `docker-compose.yml`, not alongside the four "heavy" labs,
because it has no internal orchestrator of its own - it's just an app
container plus MongoDB - but it does need to be *built*, since OWASP never
publishes a NodeGoat image. Rather than a git submodule (which would need an
extra `git submodule update --init` step before the bare `docker compose up
--build` command works), `labs/nodegoat/Dockerfile` clones NodeGoat itself
during the build, pinned to a known-good commit via the `NODEGOAT_REF` build
arg in `.env`. That's the one deliberate asymmetry in this layout: the four
heavy labs are submodules because their *own compose stacks* need to exist
on disk for `make <name>` to `cd` into; NodeGoat only needs its source
inside the image, which the Dockerfile can fetch itself.

## Quick start - everything, with no flags

```bash
git clone https://github.com/<you>/All-Web-Vuln-Env.git
cd All-Web-Vuln-Env
docker compose up --build
```

Note there's no `--recurse-submodules` here, deliberately - a plain clone is
enough for this command. That's it - no `make`, no `--profile` flag needed.
This starts all 9 labs in `docker-compose.yml` (Juice Shop, DVWA, bWAPP,
Mutillidae, NodeGoat, DVNA, DVGA, Broken Crystals, **and** Hackazon). It
works with zero setup because the committed `.env` sets
`COMPOSE_PROFILES=all`, and every image-based service has
`pull_policy: always`, so this same command also re-checks for newer images
each time you run it - see "Defaults" below.

The first run pulls 9 images and builds NodeGoat from source, so expect it
to take a while (the images alone total several GB) - subsequent runs are
much faster since Docker caches layers.

The four heavy labs (crAPI, PyGoat, VulnerableApp, DVWS-node) are
intentionally **not** part of that command - see "Architecture" above for
why, and **do** need their submodules fetched first:

```bash
git submodule update --init --recursive   # or: make init
make crapi            # OWASP crAPI
make pygoat           # OWASP PyGoat v3 (first run builds lab images - be patient)
make vulnerableapp    # OWASP VulnerableApp
make dvws             # DVWS-node
```

Each has a matching `make <name>-down`. `docker compose down` only stops the
9-lab project; it does not touch the heavy labs, since they're separate
compose projects by design.

Run `make check` (or `bash scripts/smoke-test.sh`) at any point for an HTTP
liveness check. It reports the 9 core labs and the 3 heavy labs separately:
a heavy lab you haven't started yet (the normal state right after a fresh
`docker compose up --build`) shows `SKIP`, not `FAIL`, and doesn't affect
the exit code - only a core-lab failure, or a heavy lab you explicitly
started that still isn't responding (`make check-strict`), does.

## Defaults

The committed `.env` (yes, committed - it holds no secrets, only
non-sensitive config, see the comment at its top) sets:

- `COMPOSE_PROFILES=all` - so a bare `docker compose up` doesn't start
  nothing (which is Compose's normal behavior for profile-gated services
  with no flag or env var set). If you'd rather the bare command default to
  *just* the core labs (skip the unmaintained Hackazon), edit `.env` and set
  `COMPOSE_PROFILES=core`, or always run `docker compose --profile core up`
  explicitly instead.
- `pull_policy: always` on every image-based service - a plain
  `docker compose up` re-checks the registry for a newer image on the
  pinned tag, instead of silently reusing a stale local copy. If you want to
  work offline from whatever's already cached, override per-run:
  `docker compose up --build --pull missing`.
- Pinned-but-mutable tags (e.g. `DVWA_TAG=latest`) - see "Pinning" further
  down if you want byte-for-byte reproducibility instead.

`make reset-env` restores `.env` to these defaults if you've edited it
locally and want to start over.

## Running only the labs you want

Compose lets you name specific services on the command line - this works
**regardless of which profile they belong to**, so you don't need to touch
`COMPOSE_PROFILES` just to run one lab. Single-container labs are one
service; a few labs are app + database/LDAP pairs, so list every container
that lab needs:

| You want... | Command |
|---|---|
| Just Juice Shop | `docker compose up juice-shop --build` |
| Just DVWA | `docker compose up dvwa --build` |
| Just bWAPP | `docker compose up bwapp --build` |
| Just Mutillidae | `docker compose up mutillidae mutillidae-db mutillidae-ldap --build` |
| Just NodeGoat | `docker compose up nodegoat nodegoat-mongo --build` |
| Just DVNA | `docker compose up dvna --build` |
| Just DVGA | `docker compose up dvga --build` |
| Just Broken Crystals | `docker compose up brokencrystals-api brokencrystals-client brokencrystals-db --build` |
| Just Hackazon | `docker compose up hackazon hackazon-db --build` |
| Core labs, skip Hackazon | `docker compose --profile core up --build` (or `make up`) |
| Only the legacy profile | `docker compose --profile legacy up --build` (or `make up-legacy`) |
| A custom combo, e.g. Juice Shop + DVWA only | `docker compose up juice-shop dvwa --build` |

`make lab LAB="<service [service...]>"` wraps the same thing, e.g.
`make lab LAB=dvwa` or `make lab LAB="nodegoat nodegoat-mongo"`.

To stop just the lab(s) you started this way: `docker compose stop <same service list>`,
or `docker compose rm -sf <same service list>` to also remove the containers.

### Known-fragile labs - read before you rely on these

- **Hackazon** (`m4n3dw0lf/hackazon`) is in the `legacy` profile, not `core`
  (`make up-legacy`). It hasn't been rebuilt in years; expect old PHP /
  MySQL client incompatibilities. It's pinned to `mysql:5.6` here because
  newer MySQL majors frequently break it outright. Treat this one as "best
  effort" - if it breaks, the fix is almost always a MySQL version
  adjustment, not a Hackazon one.
- **bWAPP** (`raesene/bwapp`) is also unmaintained upstream (the source repo
  is archived). It still generally works because it's a fully
  self-contained LAMP image, but has no security patches of its own beyond
  what's baked into that image.
- **PyGoat**: the `pygoat/pygoat` image on Docker Hub is the old v2 release
  and does **not** include the current v3 labs - this is why `labs/pygoat`
  runs PyGoat's own `docker compose` setup (with Traefik) instead of a
  plain image pull.

## Port map (core + legacy profiles)

| Lab | URL | First-run setup |
|---|---|---|
| OWASP Juice Shop | http://127.0.0.1:3010 | none |
| DVWA | http://127.0.0.1:8080 | click "Create / Reset Database" |
| bWAPP | http://127.0.0.1:8081/install.php | visit `/install.php` once |
| OWASP Mutillidae II | http://127.0.0.1:8082 | optional: use the in-app "setup/reset DB" page |
| OWASP NodeGoat | http://127.0.0.1:4000 | none (DB reset runs automatically on container start) |
| DVNA | http://127.0.0.1:9090 | none (`:sqlite` tag) |
| DVGA | http://127.0.0.1:5013 | none |
| Broken Crystals | http://127.0.0.1:8092 (UI), http://127.0.0.1:3001 (API) | none |
| Hackazon (`legacy`) | http://127.0.0.1:8086 | DB import may be required - see `labs` note above |

Heavy labs (ports are each project's own default; see their READMEs under
`labs/<name>/`):

| Lab | Typical URL |
|---|---|
| OWASP crAPI | http://127.0.0.1:8888 (mailhog UI on 8025) |
| OWASP PyGoat v3 | http://lvh.me:8000 (not `localhost` - the lab sandboxes need the `*.lvh.me` wildcard DNS) |
| OWASP VulnerableApp | http://127.0.0.1:80 |
| DVWS-node | http://127.0.0.1:80 |

Two labs (VulnerableApp and DVWS-node) both default to host port 80. Don't
start them at the same time unless you've edited one of their compose
overrides to use a different port - see each project's own
`docker-compose.yml` under `labs/`.

## Troubleshooting: `Conflict. The container name "/x" is already in use`

This means two different checkouts/clones of this repo (or two different
directories, e.g. you unzipped it twice) both tried to run the same stack,
and Docker container names are global to the whole daemon - they aren't
scoped per Compose project the way volumes and networks are. The top-level
`name: all-web-vuln-env` pin in `docker-compose.yml` mostly prevents this
(every checkout now resolves to the same project, so Compose recognizes
existing containers as its own instead of colliding with them), but if
you're recovering from this happening already, clean up with:

```bash
docker rm -f juice-shop dvwa bwapp mutillidae mutillidae-db mutillidae-ldap \
  nodegoat nodegoat-mongo dvna dvga hackazon hackazon-db \
  brokencrystals-db brokencrystals-api brokencrystals-client 2>/dev/null
docker compose down --remove-orphans   # from the one directory you're keeping
docker compose up -d
```

Then settle on a single working copy of this repo going forward and delete
any duplicates - if you re-download an updated zip, remove the old
extracted folder first rather than extracting alongside it.

## Troubleshooting: `make check` fails for every single lab

If `scripts/smoke-test.sh` reports `FAIL` for every lab at once (not just
one or two), that's a different signal than "these specific apps are
broken" - it almost always means **nothing is running at all**, usually
because `docker compose up --build` was started without `-d` (so it's
attached to your terminal in the foreground), and Ctrl-C to get your prompt
back sent `SIGINT` to Compose, which stops every container.

Check: `docker compose ps` - if everything shows `Exited` rather than `Up`,
that's it. Fix:

```bash
docker compose up -d   # detached - images/builds are already cached, so this is fast
make check              # re-run once containers report Up
```

If `make check` instead shows a handful of specific `FAIL`s with real HTTP
codes (not `000`) while others pass, that's the normal case this script is
for - a lab-specific issue, not an "everything is down" issue. Chase those
individually: `docker compose logs <service> --tail=100`, and for anything
that looks reachable from curl but wrong in a browser (redirect loops,
blank pages), test with `curl -v <url>` first, since it won't auto-upgrade
to HTTPS or follow redirects the way a browser might.

## Keeping the environment current

`make update` does two things:
1. `git submodule update --remote --merge` - fast-forwards each of the four
   heavy labs to the latest commit on its tracked branch.
2. `docker compose --profile all pull` - re-pulls every pinned image tag.

NodeGoat isn't touched by either step, since it's not a submodule and has no
registry image to pull - it's pinned by `NODEGOAT_REF` in `.env`. To update
it: bump `NODEGOAT_REF` to a newer commit SHA, then
`docker compose build --no-cache nodegoat` (plain `--build` alone won't
re-fetch source if the ref string is unchanged, since Docker caches that
build layer).

Nothing here auto-commits or auto-deploys. Review `git diff` (submodule
pointer bumps) before merging, and run `make check` before trusting the
result.

The `.github/workflows/update-check.yml` workflow runs this same sequence
weekly in CI, smoke-tests the result, and opens a tracking issue only when
something actually moved or broke - so staleness surfaces on its own
schedule instead of being discovered mid-session.

### Pinning, instead of tracking `:latest`

The committed `.env` tracks `:latest` for every tag, for simplicity. Before
using this for a real class or assessment, pin every tag to a digest or
version you've verified:

```bash
docker inspect --format='{{index .RepoDigests 0}}' bkimminich/juice-shop:latest
```

Put the resulting `image@sha256:...` reference in `.env`, or replace the tag
variable in `docker-compose.yml` directly. This is the only way to
guarantee the environment behaves identically across every student's
machine, every time.

## Adding a lab later

- **Self-contained image, no proxy of its own** -> add a service to
  `docker-compose.yml`, in the `core` or `legacy` profile list.
- **Ships its own multi-service compose / reverse proxy / dynamic
  containers** -> add it as a submodule under `labs/`, wire a `make <name>`
  / `make <name>-down` pair into the `Makefile`, and add its URL to
  `scripts/smoke-test.sh`.

## License

Each application in `labs/` and referenced by image name retains its own
upstream license. This repository's own glue code (compose file, Makefile,
scripts, workflows) is provided as-is for authorized security training use.
