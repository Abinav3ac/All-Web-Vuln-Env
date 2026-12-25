<p align="center">
  <img src="Assets/Banner.png" alt="All-Web-Vuln-Env Banner" width="100%"/>
</p>

<p align="center">
  <h1 align="center">All-Web-Vuln-Env</h1>
  <p align="center"><b>Integrated Web Application Vulnerability Training Environment</b></p>
  <p align="center">13 Vulnerable Applications · Docker-Based Lab Orchestration · Unified Environment Management</p>
</p>

<p align="center">
  <!-- Project Identity -->
  <img src="https://img.shields.io/badge/version-1.0.0-red?style=flat-square" alt="Version"/>
  <img src="https://img.shields.io/badge/platform-Linux-blue?style=flat-square&logo=linux&logoColor=white" alt="Platform"/>
  <img src="https://img.shields.io/badge/docker-Compose-2496ED?style=flat-square&logo=docker&logoColor=white" alt="Docker Compose"/>
  <img src="https://img.shields.io/badge/project-Project--Hellhound-black?style=flat-square&logo=github" alt="Project Hellhound"/>

  <!-- Core Focus -->
  <img src="https://img.shields.io/badge/focus-Web%20Application%20Security-orange?style=flat-square" alt="Web Security"/>
  <img src="https://img.shields.io/badge/environment-Training%20Lab-purple?style=flat-square" alt="Training Environment"/>
  <img src="https://img.shields.io/badge/applications-13-blueviolet?style=flat-square" alt="13 Applications"/>
  <img src="https://img.shields.io/badge/orchestration-Multi--Compose-informational?style=flat-square" alt="Multi Compose"/>

  <!-- Infrastructure -->
  <img src="https://img.shields.io/badge/runtime-Docker-blue?style=flat-square&logo=docker" alt="Docker"/>
  <img src="https://img.shields.io/badge/build-GNU%20Make-lightgrey?style=flat-square" alt="GNU Make"/>
  <img src="https://img.shields.io/badge/network-Loopback%20Bound-success?style=flat-square" alt="Loopback Bound"/>
  <img src="https://img.shields.io/badge/automation-GitHub%20Actions-black?style=flat-square&logo=githubactions" alt="GitHub Actions"/>

  <!-- Security -->
  <img src="https://img.shields.io/badge/security-Intentionally%20Vulnerable-critical?style=flat-square" alt="Intentionally Vulnerable"/>
  <img src="https://img.shields.io/badge/testing-Authorized-yellow?style=flat-square" alt="Authorized Testing"/>
  <img src="https://img.shields.io/badge/deployment-Local%20Only-success?style=flat-square" alt="Local Deployment"/>
</p>

---

## What is All-Web-Vuln-Env?

All-Web-Vuln-Env is an integrated **web application vulnerability training environment** designed to consolidate 13 intentionally vulnerable web applications into a single, manageable local laboratory.

The project provides a unified Docker-based deployment and management interface while preserving the original Docker Compose configurations of independently maintained upstream applications.

Instead of manually cloning, configuring, and starting each vulnerable application individually, All-Web-Vuln-Env coordinates their deployment through a centralized GNU Make interface.

The environment combines nine root-project services with four independently managed upstream application stacks, providing a broad collection of web security testing targets for penetration testing, vulnerability research, security experimentation, and hands-on learning.

All host-published service ports in the integrated configuration are bound to loopback interfaces to restrict access to the local machine.

### Key Capabilities

- **13 Vulnerable Applications** — Consolidates thirteen intentionally vulnerable web applications into one training environment.
- **Unified Deployment** — Starts the complete laboratory through a single `make up-all` command.
- **Multi-Compose Orchestration** — Coordinates five independent Docker Compose projects without merging their original application definitions.
- **Automated Lab Initialization** — Automatically fetches four upstream repositories when required.
- **Centralized Management** — Provides suite-wide and individual lab lifecycle commands through GNU Make.
- **Isolated Application Stacks** — Preserves upstream service dependencies, networks, volumes, and Compose lifecycles.
- **Conflict-Free Port Mapping** — Uses local port overrides to prevent host-port collisions between applications.
- **Loopback Network Binding** — Restricts integrated host-published services to `127.0.0.1`.
- **Health Verification** — Performs HTTP liveness checks against configured lab endpoints.
- **Upstream Synchronization** — Supports controlled upstream repository updates and Docker image refreshes.
- **Automated Configuration Validation** — Uses GitHub Actions to validate integrated Compose configurations and root-project liveness.
- **Reproducible Training Infrastructure** — Supports deliberate source revision pinning and immutable Docker image references.

---

## Quick Start

### Prerequisites

Ensure the following dependencies are installed:

| Requirement | Purpose |
|---|---|
| Git | Fetches and manages upstream repositories. |
| Docker Engine | Runs application containers. |
| Docker Compose v2.24+ | Manages containerized application stacks. |
| GNU Make | Provides unified environment management commands. |

### Installation

Clone the repository and enter its directory:

```bash
git clone https://github.com/Abinav3ac/All-Web-Vuln-Env.git

cd All-Web-Vuln-Env
```

Start the complete training environment:

```bash
make up-all
```

The `make up-all` command:

1. Fetches the four upstream application repositories into `labs/` if they are not already available.
2. Starts the nine services/stacks managed by the root Docker Compose project.
3. Starts OWASP crAPI, OWASP PyGoat, OWASP VulnerableApp, and DVWS using their respective upstream Compose configurations.

The initial deployment may take considerable time because Docker must download several images and build application containers. VulnerableApp additionally uses Ollama and associated model assets, which can require substantial storage.

### Verify the environment

```bash
make ps
make check
```

For strict health verification:

```bash
make check-strict
```

`make check` reports unavailable or unstarted applications as skipped, whereas `make check-strict` fails when any configured lab endpoint is unavailable.

---

## Labs & Default URLs

All thirteen applications are integrated into the training environment.

The following addresses represent the current configured defaults.

| Application | Local URL | Compose Source |
|---|---|---|
| OWASP Juice Shop | `http://127.0.0.1:3010` | `docker-compose.yml` |
| DVWA | `http://127.0.0.1:8080` | `docker-compose.yml` |
| bWAPP | `http://127.0.0.1:8081` | `docker-compose.yml` |
| OWASP Mutillidae II | `http://127.0.0.1:8082` | `docker-compose.yml` |
| OWASP NodeGoat | `http://127.0.0.1:4000` | `docker-compose.yml` |
| DVNA | `http://127.0.0.1:9090` | `docker-compose.yml` |
| DVGA | `http://127.0.0.1:5013` | `docker-compose.yml` |
| Broken Crystals | `http://127.0.0.1:8092` | `docker-compose.yml` |
| Hackazon | `http://127.0.0.1:8086` | `docker-compose.yml` |
| OWASP crAPI | `http://127.0.0.1:8888` | `labs/crapi/deploy/docker/docker-compose.yml` |
| OWASP PyGoat | `http://127.0.0.1:8000` | `labs/pygoat/docker-compose.yml` |
| OWASP VulnerableApp | `http://127.0.0.1:8085` | Upstream Compose + local override |
| DVWS | `http://127.0.0.1:8087` | `labs/dvws-node/docker-compose.yml` |

### Additional Service Endpoints

Some applications expose additional infrastructure services.

| Service | Local URL | Purpose |
|---|---|---|
| PyGoat Traefik | `http://lvh.me` | PyGoat lab routing |
| PyGoat Traefik Dashboard | `http://127.0.0.1:18080` | Reverse-proxy dashboard |
| VulnerableApp MongoDB | `127.0.0.1:27018` | Database service |
| VulnerableApp Ollama | `127.0.0.1:11435` | Local LLM inference service |
| VulnerableApp Mailpit | `http://127.0.0.1:8026` | Email testing interface |

PyGoat uses Traefik for its lab routing, while its main application remains accessible through port `8000`.

VulnerableApp uses dedicated host-port overrides to avoid conflicts with other applications running on the same machine.

**Network isolation:** The integrated host bindings use loopback interfaces. Do not expose these deliberately vulnerable applications through public interfaces, reverse proxies, tunnels, or untrusted networks.

---

## Environment Architecture

All-Web-Vuln-Env uses a multi-project Docker Compose architecture.

Instead of combining every upstream application into one large Compose definition, the environment maintains a central orchestration layer that coordinates independently managed application stacks.



### Architecture Overview

```text
                    ALL-WEB-VULN-ENV
                           |
                    GNU Make Interface
                           |
                  Central Orchestration
                           |
              +------------+------------+
              |                         |
        Root Compose Project      Upstream Projects
              |                         |
       9 Applications             4 Independent Stacks
              |                         |
       +------+------+       +----------+----------+
       |      |      |       |          |          |
     Juice   DVWA  NodeGoat  crAPI     PyGoat   VulnerableApp
     Shop    bWAPP   DVNA    DVWS       etc.      etc.
       |      |      |
       +------+------+
              |
       Docker Engine
              |
       Local Host Network
         127.0.0.1
```

### Compose Project Structure

| Project | Management | Applications |
|---|---|---|
| Root Compose | `docker-compose.yml` | Nine integrated services/stacks |
| crAPI | Upstream Compose | OWASP crAPI |
| PyGoat | Upstream Compose | OWASP PyGoat |
| VulnerableApp | Upstream Compose + local override | OWASP VulnerableApp |
| DVWS | Upstream Compose | DVWS |

The five Compose projects maintain independent lifecycle and volume naming.

This architecture prevents the central repository from silently modifying or forking upstream application definitions.

### Core Infrastructure Components

| Component | Location | Responsibility |
|---|---|---|
| Central Orchestrator | `Makefile` | Coordinates deployment, shutdown, updates, and individual lab management. |
| Root Compose Configuration | `docker-compose.yml` | Defines the nine root-project services/stacks. |
| Environment Configuration | `.env.example` | Provides image configuration and NodeGoat source revision settings. |
| Compose Overrides | `compose-overrides/` | Defines local port and loopback binding adjustments. |
| Upstream Initializer | `scripts/init-labs.sh` | Fetches missing upstream application repositories. |
| Health Verification | `scripts/smoke-test.sh` | Performs HTTP liveness checks against configured endpoints. |
| NodeGoat Builder | `labs/nodegoat/Dockerfile` | Builds NodeGoat from its pinned upstream commit. |
| Upstream Applications | `labs/` | Stores independently managed application repositories. |

---

## Deployment & Lifecycle Management

All-Web-Vuln-Env exposes a centralized Makefile interface for managing the complete environment or individual application stacks.

### Suite Management

| Command | Description |
|---|---|
| `make init` | Fetches the four upstream Compose projects. |
| `make up-all` | Starts all thirteen applications. |
| `make up` | Starts the root Compose project, excluding Hackazon. |
| `make up-legacy` | Starts Hackazon and its database. |
| `make down-all` | Stops the complete training environment. |
| `make down` | Stops only the root Compose project. |
| `make ps` | Displays root-project containers. |
| `make check` | Performs HTTP liveness checks. |
| `make check-strict` | Fails when any lab endpoint is unavailable. |
| `make update` | Updates upstream checkouts and pulls suite images. |
| `make clean` | Stops all projects and deletes their volumes and data. |

### Individual Application Management

Each independently managed upstream stack can be controlled separately.

```bash
# OWASP crAPI
make crapi
make crapi-down

# OWASP PyGoat
make pygoat
make pygoat-down

# OWASP VulnerableApp
make vulnerableapp
make vulnerableapp-down

# DVWS
make dvws
make dvws-down
```

These commands continue to use the respective Docker Compose configurations rather than installing applications directly onto the host operating system.

### Start an Individual Root Service

```bash
make lab LAB=dvwa
```

For applications with multiple dependent services:

```bash
make lab LAB="mutillidae mutillidae-db mutillidae-ldap"
```

Service names must match those defined in the root Compose configuration.

---

## Application Integration

The repository integrates independently maintained vulnerable applications without requiring their original Compose definitions to be merged.

### Upstream Repository Management

Four upstream projects are fetched automatically by `make init`.

| Application | Integration Method |
|---|---|
| OWASP crAPI | Upstream repository and Docker Compose configuration |
| OWASP PyGoat | Upstream repository and Docker Compose configuration |
| OWASP VulnerableApp | Upstream repository with local Compose overrides |
| DVWS | Upstream repository and Docker Compose configuration |

The repositories are shallow clones rather than Git submodules.

This approach keeps the main repository independently cloneable and avoids dependencies on incorrectly configured submodule gitlinks.

### Application-Specific Integration

<p align="center">
  <img src="Assets/Vuln-Catalog/1.Juice Shop.png" alt="All-Web-Vuln-Env 1.Juice Shop" width="100%"/>
</p>

1.OWASP Juice Shop
- Uses the official upstream Docker image.
- Runs the vulnerable application inside a Docker container.
- Exposes the web application through a configurable host port.
- Provides intentionally vulnerable features covering OWASP Top 10 categories.
- Supports hands-on testing of authentication, authorization, injection, API security, and business-logic vulnerabilities.

<p align="center">
  <img src="Assets/Vuln-Catalog/2.DVWA.png" alt="All-Web-Vuln-Env 2.DVWA" width="100%"/>
</p>

2.DVWA (Damn Vulnerable Web Application)
- Uses the official upstream Docker image.
- Runs the application with its required web server and database services.
- Exposes the web interface through a configurable host port.
- Includes multiple vulnerability modules with adjustable security levels.
- Supports practical testing of SQL injection, XSS, command injection, file inclusion, CSRF, and authentication weaknesses.

<p align="center">
  <img src="Assets/Vuln-Catalog/3.bWAPP.png" alt="All-Web-Vuln-Env 3.bWAPP" width="100%"/>
</p>

3.bWAPP (Buggy Web Application)
- Uses its upstream Docker image or deployment configuration.
- Runs the application with its required web server and database services.
- Exposes the web interface through a configurable host port.
- Includes more than 100 intentionally vulnerable web application exercises.
- Supports testing of SQL injection, cross-site scripting, file inclusion, authentication flaws, directory traversal, and other common web vulnerabilities.

<p align="center">
  <img src="Assets/Vuln-Catalog/4.Mutillidae II.png" alt="All-Web-Vuln-Env 4.Mutillidae II" width="100%"/>
</p>

4.OWASP Mutillidae II
- Uses its upstream Docker image for containerized deployment.
- Runs the application with its required web server and database services.
- Exposes the web interface through a configurable host port.
- Provides intentionally vulnerable modules mapped to OWASP security risks.
- Supports practical testing of SQL injection, XSS, CSRF, authentication weaknesses, file inclusion, and security misconfigurations.

<p align="center">
  <img src="Assets/Vuln-Catalog/5.NodeGoat.png" alt="All-Web-Vuln-Env 5.NodeGoat" width="100%"/>
</p>

5.OWASP NodeGoat
- Builds the application using its local Dockerfile.
- Uses NODEGOAT_REF in .env to specify the source revision.
- Requires an explicit revision update when changing the upstream source version.
- Rebuilds the Docker image to apply source revision changes.
- Provides hands-on exercises covering NoSQL injection, authentication flaws, session management, access-control weaknesses, and other OWASP Top 10 vulnerabilities.

<p align="center">
  <img src="Assets/Vuln-Catalog/6.DVNA.png" alt="All-Web-Vuln-Env 6.DVNA" width="100%"/>
</p>

6.DVNA (Damn Vulnerable NodeJS Application)
- Uses its upstream Docker configuration for deployment.
- Runs the vulnerable application in a Node.js environment.
- Exposes the web interface through a configurable host port.
- Includes intentionally vulnerable Node.js and Express.js components.
- Supports testing of injection flaws, XSS, authentication weaknesses, insecure deserialization, and server-side security vulnerabilities.

<p align="center">
  <img src="Assets/Vuln-Catalog/7.DVGA.png" alt="All-Web-Vuln-Env 7.DVGA" width="100%"/>
</p>

7.DVGA (Damn Vulnerable GraphQL Application)
- Uses its upstream Docker configuration for deployment.
- Runs the vulnerable GraphQL application inside a Docker container.
- Exposes the GraphQL API through a configurable host port.
- Provides intentionally vulnerable GraphQL queries, mutations, and schema configurations.
- Supports testing of introspection abuse, authorization flaws, injection attacks, information disclosure, and GraphQL-specific security weaknesses.

<p align="center">
  <img src="Assets/Vuln-Catalog/8.Broken Crystals.png" alt="All-Web-Vuln-Env 8.Broken Crystals" width="100%"/>
</p>

8.Broken Crystals
- Uses its upstream Docker configuration for deployment.
- Runs the vulnerable application within a containerized environment.
- Exposes the web interface through a configurable host port.
- Provides intentionally vulnerable features based on modern web application architectures.
- Supports testing of authentication flaws, access-control weaknesses, injection attacks, API vulnerabilities, and security misconfigurations.

<p align="center">
  <img src="Assets/Vuln-Catalog/9.Hackazon.png" alt="All-Web-Vuln-Env 9.Hackazon" width="100%"/>
</p>

9.Hackazon
- Uses its upstream Docker configuration for deployment.
- Runs a deliberately vulnerable e-commerce application in a containerized environment.
- Exposes the web interface through a configurable host port.
- Simulates real-world shopping workflows, including user accounts, product catalogs, carts, and checkout operations.
- Supports testing of SQL injection, XSS, authentication flaws, session vulnerabilities, insecure direct object references, and business-logic weaknesses.

<p align="center">
  <img src="Assets/Vuln-Catalog/10.crAPI.png" alt="All-Web-Vuln-Env 10.crAPI" width="100%"/>
</p>

10.OWASP crAPI (Completely Ridiculous API)
- Uses its upstream Docker Compose configuration.
- Deploys a microservices-based vulnerable API environment.
- Runs dedicated services for the application, identity management, and supporting infrastructure.
- Exposes API endpoints through configurable host ports.
- Supports testing of broken object-level authorization (BOLA), broken authentication, excessive data exposure, mass assignment, and other API security vulnerabilities.

<p align="center">
  <img src="Assets/Vuln-Catalog/11.PyGoat.png" alt="All-Web-Vuln-Env 11.PyGoat" width="100%"/>
</p>

11.OWASP PyGoat
- Uses its upstream Docker Compose configuration.
- Routes lab endpoints through Traefik.
- Exposes the main application on port 8000.
- Uses port 18080 for the Traefik dashboard.
- Includes an initialization adjustment for offline runtime-wheel installation.

<p align="center">
  <img src="Assets/Vuln-Catalog/12.VulnerableApp.png" alt="All-Web-Vuln-Env 12.VulnerableApp" width="100%"/>
</p>

12.OWASP VulnerableApp
- Uses its upstream Docker Compose definition.
- Applies local port overrides to prevent service conflicts.
- Exposes MongoDB, Ollama, and Mailpit through dedicated host ports.
- Integrates Ollama and associated models for LLM security exercises.
- Supports practical testing of vulnerabilities in LLM-integrated web applications and supporting services.

<p align="center">
  <img src="Assets/Vuln-Catalog/13.DVWS.png" alt="All-Web-Vuln-Env 13.DVWS" width="100%"/>
</p>

13.DVWS (Damn Vulnerable Web Services)
- Uses its supported EXPRESS_JS_PORT configuration.
- Overrides the default application port to avoid host-port conflicts.
- Runs the vulnerable web services application in a Node.js environment.
- Exposes intentionally vulnerable web service endpoints through a configurable host port.
- Supports testing of API security flaws, injection vulnerabilities, authentication weaknesses, and insecure service configurations.



---

## Configuration & Network Isolation

Network isolation is a fundamental part of the integrated environment.

All host-published ports in the root Compose project are configured to bind to `127.0.0.1`.

The independent upstream stacks use local Compose overrides where required.

### Network Configuration

| Configuration | Purpose |
|---|---|
| Loopback binding | Restricts host-published services to the local machine. |
| Port overrides | Prevents collisions between independently managed applications. |
| Independent Compose networks | Preserves upstream application networking requirements. |
| Separate volume namespaces | Maintains independent project data and lifecycle. |
| Traefik routing | Provides PyGoat lab routing through `lvh.me`. |

### Important Security Considerations

- Do not bind vulnerable applications to `0.0.0.0` or public network interfaces.
- Do not expose Docker daemon access to untrusted users.
- Avoid forwarding vulnerable application ports through routers or cloud tunnels.
- Keep the laboratory isolated from production infrastructure.
- Treat application credentials and training data as disposable.
- Remember that loopback host bindings do not automatically eliminate all container-network exposure or host-level risks.

---

## Updates & Maintenance

All-Web-Vuln-Env supports upstream source synchronization and Docker image refresh operations.

### Update the Environment

```bash
make update
```

This operation:

1. Runs `git pull --ff-only` inside each of the four upstream repositories.
2. Pulls images used by all five Compose projects.
3. Keeps upstream repository management separate from the central project.

Review upstream changes before using the updated applications for training.

### NodeGoat Version Management

NodeGoat uses a pinned source revision defined by `NODEGOAT_REF` in `.env`.

To update NodeGoat:

1. Review the intended upstream commit.
2. Update `NODEGOAT_REF`.
3. Rebuild the NodeGoat image.

```bash
docker compose build --no-cache nodegoat
```

### Full Image Refresh

To remove unused images and rebuild the environment:

```bash
make clean

docker image prune -a

make up-all
```

**Warning:** `docker image prune -a` removes all unused Docker images on the host, including images used by unrelated projects.

The environment will need to download its images again, including the large VulnerableApp Ollama image and associated model assets.

### Automated Validation

The repository includes GitHub Actions automation.

| Workflow | Responsibility |
|---|---|
| Pull Request Validation | Fetches upstream Compose projects and validates integrated configurations. |
| Weekly Validation | Checks upstream integration and root-project HTTP liveness. |
| Failure Notification | Opens a GitHub issue when scheduled validation fails. |

The weekly workflow does not automatically merge upstream changes.

For reproducible training sessions, use verified immutable Docker image tags or pin image digests instead of relying exclusively on mutable tags such as `latest`.

---

## Project Structure

```text
All-Web-Vuln-Env/
│
├── docker-compose.yml
├── Makefile
├── .env.example
│
├── compose-overrides/
│
├── labs/
│   │
│   ├── nodegoat/
│   │   └── Dockerfile
│   │
│   ├── crapi/
│   │
│   ├── pygoat/
│   │
│   ├── vulnerableapp/
│   │
│   └── dvws-node/
│
├── scripts/
│   ├── init-labs.sh
│   └── smoke-test.sh
│
└── README.md
```

### Directory Responsibilities

| Directory / File | Description |
|---|---|
| `docker-compose.yml` | Defines the nine root-project application services/stacks. |
| `Makefile` | Provides centralized suite and individual lab commands. |
| `.env.example` | Documents environment variables, image tags, and source revision configuration. |
| `compose-overrides/` | Stores local integration overrides. |
| `labs/nodegoat/` | Contains the NodeGoat Docker build configuration. |
| `labs/crapi/` | Contains the fetched crAPI upstream project. |
| `labs/pygoat/` | Contains the fetched PyGoat upstream project. |
| `labs/vulnerableapp/` | Contains the fetched VulnerableApp upstream project. |
| `labs/dvws-node/` | Contains the fetched DVWS upstream project. |
| `scripts/init-labs.sh` | Initializes missing upstream repositories. |
| `scripts/smoke-test.sh` | Executes HTTP liveness checks. |

The four upstream directories are populated through `make init`; they are not Git submodules.

---

## Troubleshooting

| Issue | Cause / Resolution |
|---|---|
| Port already in use | Identify the process or container occupying the port. Stop it or modify the corresponding published port. Keep the binding restricted to loopback. |
| Application fails to start | Inspect the individual application's Compose logs. |
| PyGoat build timeout | Run `make up-all` again. The initialization step handles the runtime-wheel installation adjustment. |
| Missing upstream Compose file | Run `make init` and inspect the clone output. |
| Upstream repository layout changed | Update the corresponding Compose path in `scripts/init-labs.sh` and the Makefile. |
| Lab state needs resetting | Use `make clean`, understanding that it removes volumes and training data. |
| Health check reports skipped labs | Start the relevant application before running the health check. |
| Docker image or model download takes too long | Verify available disk space, network connectivity, and Docker image-pull progress. |

### Inspect Application Logs

The root project's logs can be inspected through Docker Compose:

```bash
docker compose logs -f
```

`make logs` displays only the root Compose project's logs.

For an independently managed upstream application, execute the corresponding Docker Compose logs command from that application's directory.

---

## Requirements

### Runtime Requirements

| Dependency | Minimum / Requirement | Purpose |
|---|---|---|
| Git | Installed | Repository management |
| Docker Engine | Installed | Container runtime |
| Docker Compose | v2.24+ | Multi-project orchestration |
| GNU Make | Installed | Environment management |

### Infrastructure Considerations

- Adequate disk space for application images, databases, and model assets.
- Sufficient memory for simultaneously running application stacks.
- Stable network connectivity during initial image downloads and builds.
- Additional storage for VulnerableApp's Ollama models.

Resource requirements vary depending on which applications are running simultaneously.

---

## Acknowledgments & Licenses

All-Web-Vuln-Env integrates projects maintained by their respective owners and communities.

The integrated applications include:

- OWASP Juice Shop
- OWASP crAPI
- OWASP Mutillidae II
- OWASP NodeGoat
- OWASP PyGoat
- OWASP VulnerableApp
- Damn Vulnerable Web Application (DVWA)
- Damn Vulnerable Web Services (DVWS)
- Damn Vulnerable Node Application (DVNA)
- Damn Vulnerable GraphQL Application (DVGA)
- bWAPP
- Hackazon
- Broken Crystals

Each application, container image, and upstream repository retains its respective licensing terms.

Review the applicable licenses before redistributing, modifying, or hosting any integrated application.

---

## Legal & Responsible Use

All-Web-Vuln-Env contains intentionally vulnerable applications designed for security training, experimentation, and authorized penetration-testing practice.

These applications may contain exploitable vulnerabilities, insecure configurations, and intentionally weakened security controls.

Before deploying the environment:

- Use a machine and network under your control.
- Keep application ports restricted to loopback interfaces.
- Never expose the environment to public or untrusted networks.
- Do not connect vulnerable applications to production infrastructure.
- Use disposable test credentials and training data.
- Review upstream application licenses and security requirements.
- Understand the implications of running untrusted or vulnerable containerized services.

Unauthorized access to systems outside your laboratory may violate applicable computer-misuse and cybersecurity laws.

> All-Web-Vuln-Env is intended exclusively for authorized security training, controlled penetration-testing laboratories, and educational research.

---

## Author

<p align="center">
  <a href="https://Abinav3ac.github.io">
    <img src="https://img.shields.io/badge/Author-ALPH4_X3-c0392b?style=for-the-badge" alt="ALPH4_X3"/>
  </a>
</p>
