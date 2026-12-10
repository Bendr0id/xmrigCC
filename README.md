# XMRigCC

**Self-hosted command & control (CC) server, web dashboard and remote management for XMRig / RandomX (Monero) mining farms** — control your whole miner fleet from one browser, on Windows, Linux, FreeBSD, macOS and Android.

XMRigCC is an open source [XMRig](https://github.com/xmrig/xmrig) fork: every miner reports status, hashrate and logs to a self-hosted CC server, and one web dashboard monitors and controls all of them — remote start/stop/reboot, config templates, remote log viewer, miner updates and offline/zero-hashrate alerts via Pushover or Telegram. It remains a full cross-platform RandomX, GhostRider, KawPow and CryptoNight CPU/GPU miner with official binaries for Windows, Linux, FreeBSD, macOS and Android.

[![Ubuntu 22.04 Build](https://github.com/Bendr0id/xmrigCC/actions/workflows/build_ubuntu.yml/badge.svg)](https://github.com/Bendr0id/xmrigCC/actions/workflows/build_ubuntu.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/bendr0id/xmrigcc.svg)](https://hub.docker.com/r/bendr0id/xmrigcc/)
[![GitHub release](https://img.shields.io/github/release/bendr0id/xmrigCC/all.svg)](https://github.com/bendr0id/xmrigCC/releases)
[![Github downloads latest](https://img.shields.io/github/downloads/bendr0id/xmrigCC/latest/total.svg)](https://github.com/bendr0id/xmrigCC/releases)
[![Github downloads total](https://img.shields.io/github/downloads/bendr0id/xmrigCC/total.svg)](https://github.com/bendr0id/xmrigCC/releases)
[![GitHub stars](https://img.shields.io/github/stars/bendr0id/xmrigCC.svg)](https://github.com/bendr0id/xmrigCC/stargazers)
[![chat on Discord](https://img.shields.io/discord/454197671528366100?logo=discord)](https://discord.gg/r3rCKTB)

<img src="https://i.imgur.com/7mi0WCe.png" width="320" alt="XMRigCC logo - remote management and monitoring for XMRig mining farms">

## Table of contents
* [What is XMRigCC?](#what-is-xmrigcc)
* [Architecture](#architecture)
* [Features](#features)
* [Screenshots](#screenshots)
* [Supported algorithms](#supported-algorithms)
* [Mining backends](#mining-backends)
* [Companion project: xmrigcc-proxy](#companion-project-xmrigcc-proxy)
* [Download](#download)
* [Quick start: CC server and dashboard](#quick-start-cc-server-and-dashboard)
* [Quick start: miner (daemon)](#quick-start-miner-daemon)
* [CC communication over Tor](#cc-communication-over-tor)
* [Full option reference](#full-option-reference)
* [Common issues](#common-issues)
* [Donations](#donations)
* [Contact](#contact)

## What is XMRigCC?

XMRigCC is a fork of [XMRig](https://github.com/xmrig/xmrig) which adds remote control and monitoring to your mining fleet. Every miner carries a built-in CC client that reports status, hashrate and logs to a self-hosted **XMRigCC server** (CC = command and control); an optional **xmrigDaemon** keeps the miner alive and applies updates. From the bundled web dashboard you control all miners in one place:

* send commands like *start/stop mining*, *restart/shutdown/reboot* or *shell execute* to a single miner or the whole fleet
* assign config templates to multiple miners with a single click and let them switch configs without connecting to each of them
* watch miner logs with the built-in remote log viewer and monitor your miners in real time
* roll out miner updates remotely with a click ([Howto](doc/REMOTE_MINER_UPDATE.md))
* get automatic notifications via **Pushover** or **Telegram** when the hashrate drops or a miner goes offline — no need to watch your miners all day

Windows, Linux, FreeBSD, macOS and Android rigs can live on a single XMRigCC server, mixed in one fleet. Everything is self-hosted - your mining data never leaves your own infrastructure.

## Architecture

Hub-and-spoke: the **CC server is the middle node** - every miner and your browser connect to it,
nothing connects to a miner. It can sit on the same network as the rigs (simplest case: no port
forward, TLS optional) or anywhere reachable from them - LAN, VPN, internet or Tor hidden service.
Either way all connections are opened outbound from the rig side: no miner ever needs an inbound
port, at most one firewall rule for the server.

```mermaid
flowchart LR
    subgraph miner [Each miner - Windows / Linux / FreeBSD / macOS / Android, no inbound ports]
        D[xmrigDaemon] --> M[xmrigMiner]
    end
    B[Browser: web dashboard]
    M <-->|status, logs, config, commands - outbound only| S[xmrigCC server: the only exposed endpoint]
    B <-->|dashboard / REST API| S
    S -->|offline / zero-hashrate alerts| N[Pushover / Telegram]
```

* **xmrigServer** — the CC server: REST API, web dashboard, notification delivery and the client update feed; the only component you expose (`--tls` server-side, `--cc-use-tls` on clients, or Tor hidden service - no public port needed)
* **xmrigDaemon** — supervisor on the rig: no network connection of its own; it applies pending miner updates, launches xmrigMiner and restarts it after crashes or exits
* **xmrigMiner** — the actual miner worker (RandomX, GhostRider, KawPow, CryptoNight, …) with built-in CC client: reports status and logs, executes remote commands and downloads updates

## Features

* Command and control server with REST API for your whole mining farm
* Web dashboard with fleet statistics and hashrate graphs (CPU + GPU)
* Remote control of miners: start/stop, restart/shutdown/reboot, remote shell execute
* Remote miner configuration: simple config editor, config templates, apply to all miners
* Remote miner upgrades (self-update from the CC server)
* Remote logging of every miner
* Monitoring with alarm notifications via Pushover and Telegram (offline, zero hashrate, recovery, hourly status)
* Daemon to restart the miner automatically
* Full SSL/TLS support for the CC communication
* Route CC communication through Tor or any SOCKS5/HTTP proxy (`--cc-socks-proxy`, `--cc-http-proxy`)
* Better performance on ARMv8 CPUs
* NUMA support

## Screenshots

**XMRigCC web dashboard — miner fleet statistics and remote control**

<img src="doc/screenshot_dashboard.png" width="800" alt="XMRigCC web dashboard showing miner fleet statistics, hashrate graphs and remote control buttons">

**XMRigCC miner console**

<img src="doc/screenshot.png" width="800" alt="XMRigCC miner console output with hashrate and connection status">

## Supported algorithms

Only the recently added algos are listed here - the complete list of all supported algorithms,
including older and removed ones, is in [doc/ALGORITHMS.md](doc/ALGORITHMS.md).

Recently added:

* **RandomX v2** RX variant (Algo: "rx/2") - 3.5.0
* **Satoshicash (SCASH)** RX variant (Algo: "rx/scash") - 3.4.9, +25% faster than cpuminer-scash
* **Equilibria (XEQ)** RX variant (Algo: "rx/xeq") - 3.4.2
* **VKAX** Ghostrider variant Mike (Algo: "ghostrider/mike") - 3.3.1
* **XDagger** RX variant (Algo: "rx/xdag") - 3.2.1

Removed as dead in 3.5.0: Virel ("rx/vrl") and Tuske ("rx/tuske").

## Mining backends
- **CPU** (x86/x64/ARMv7/ARMv8/RISC-V)
- **OpenCL** for AMD GPUs.
- **CUDA** for NVIDIA GPUs use: 
     - XMRig's official [CUDA plugin](https://github.com/xmrig/xmrig-cuda/releases) 
     - MoneroOcean's [CUDA plugin](https://github.com/MoneroOcean/xmrig-cuda/releases) **with CN/GPU** support

## Companion project: xmrigcc-proxy

[xmrigcc-proxy](https://github.com/Bendr0id/xmrigcc-proxy) is a high-performance Monero Stratum proxy for XMRigCC: miners connect to the proxy like they would to a pool, and the proxy forwards the jobs to the upstream pool — it consolidates tens of thousands of worker connections into a handful of pool-side connections and is compatible with all algorithms supported by XMRigCC.

## Download
* Binary releases: https://github.com/Bendr0id/xmrigCC/releases
* Docker image (server + dashboard): https://hub.docker.com/r/bendr0id/xmrigcc/
* Git tree: https://github.com/Bendr0id/xmrigCC.git
    * Clone with `git clone https://github.com/Bendr0id/xmrigCC.git` :hammer: [official XMRig Build instructions](https://xmrig.com/docs/miner/build)
* Wiki, building and howtos: https://github.com/Bendr0id/xmrigCC/wiki/

## Quick start: CC server and dashboard

Start the XMRigCC server (CC server + web dashboard + REST API):
```
xmrigServer --port=3344 --user=admin --pass=pass --token=SECRET_TOKEN_TO_ACCESS_CC_SERVER
```
Then open `http://your-server:3344` in a browser. Full option list in the [option reference](#full-option-reference).

## Quick start: miner (daemon)

Start a miner rig connected to the CC server:
```
xmrigDaemon -o pool.hashvault.pro:5555 -u YOUR_WALLET -p x -k --cc-url=IP_OF_CC_SERVER:PORT --cc-access-token=SECRET_TOKEN_TO_ACCESS_CC_SERVER --cc-worker-id=OPTIONAL_WORKER_NAME
```
Full option list in the [option reference](#full-option-reference).

## CC communication over Tor

The CC client can route all communication with the CC server through a SOCKS5 proxy — e.g. through Tor. The CC server hostname (including `.onion` addresses) is resolved by Tor itself, so the miner needs neither DNS nor a direct route to the server, and the server needs no public port or port forward:

```
# miner rig with a local Tor SOCKS5 proxy on port 9050
xmrigDaemon -o pool.example.org:3333 -u YOUR_WALLET -p x \
    --cc-url=YOURONIONADDRESS.onion:3344 \
    --cc-socks-proxy=127.0.0.1:9050 \
    --cc-access-token=SECRET_TOKEN_TO_ACCESS_CC_SERVER
```

On the server side, expose the CC server as a Tor hidden service (`torrc`):

```
HiddenServiceDir /var/lib/tor/xmrigcc-server/
HiddenServicePort 3344 127.0.0.1:3344
```

The onion hostname is then in `/var/lib/tor/xmrigcc-server/hostname` — use it in `--cc-url` on the miners. The dashboard works the same way: open `http://<onion-hostname>:3344` in a Tor Browser.

Notes:
* `--cc-http-proxy=URL` works the same way for regular HTTP proxies.
* Tor already provides transport encryption; add `--cc-use-tls` on top if you want it. The access token remains the authentication factor.
* In the JSON config, every server entry carries its own `socks-proxy`/`http-proxy` key, so failover servers can use different routes.
* The scheme prefix (`http://`, `https://`, `socks5://`) is optional and ignored - pass plain `host:port`.

## Full option reference

### Options xmrigServer
```
  -b, --bind arg                The CC Server bind ip (default: 0.0.0.0)
  -p, --port N                  The CC Server port
  -U, --user arg                The CC Server admin user
  -P, --pass arg                The CC Server admin pass
  -T, --token arg               The CC Server access token for the CC Client
  -t, --tls                     Enable SSL/TLS support
  -K, --key-file FILE           The private key file to use when TLS is ON
                                (default: server.key)
  -C, --cert-file FILE          The cert file to use when TLS is ON (default:
                                server.pem)
  -B, --background              Run the Server in the background
  -S, --syslog                  Log to the syslog
      --no-colors               Disable colored output
      --pushover-user-key arg   The user key for pushover notifications
      --pushover-api-token arg  The api token/keytoken of the application for
                                pushover notification
      --telegram-bot-token arg  The bot token for telegram notifications
      --telegram-chat-id arg    The chat-id for telegram notifications
      --push-miner-offline-info
                                Push notification for offline miners and
                                recovery (default: true)
      --push-miner-zero-hash-info
                                Push notification when miner reports 0
                                hashrate and recovers (default: true)
      --push-periodic-mining-status
                                Push every hour a status notification
                                (default: true)
      --custom-dashboard FILE   The custom dashboard to use (default:
                                index.html)
      --client-config-folder FOLDER
                                The CC Server access token for the CC Client
      --log-file FILE           The log file to write
      --client-log-lines-history N
                                Maximum lines of log history kept per miner
                                (default: 1000)
  -c, --config FILE             The JSON-format configuration file to use
  -h, --help                    Print this help
```

### Options xmrigDaemon
```
Network:
  -o, --url=URL                 URL of mining server
  -a, --algo=ALGO               mining algorithm (https://github.com/Bendr0id/xmrigCC/blob/master/doc/ALGORITHMS.md)
      --coin=COIN               specify coin instead of algorithm
  -u, --user=USERNAME           username for mining server
  -p, --pass=PASSWORD           password for mining server
  -O, --userpass=U:P            username:password pair for mining server
  -x, --proxy=HOST:PORT         connect through a SOCKS5 proxy
  -k, --keepalive               send keepalived packet for prevent timeout (needs pool support)
      --nicehash                enable nicehash.com support
      --rig-id=ID               rig identifier for pool-side statistics (needs pool support)
      --tls                     enable SSL/TLS support (needs pool support)
      --tls-fingerprint=HEX     pool TLS certificate fingerprint for strict certificate pinning
      --dns-ipv6                prefer IPv6 records from DNS responses
      --dns-ttl=N               N seconds (default: 30) TTL for internal DNS cache
      --daemon                  use daemon RPC instead of pool for solo mining
      --daemon-poll-interval=N  daemon poll interval in milliseconds (default: 1000)
      --self-select=URL         self-select block templates from URL
      --submit-to-origin        also submit solution back to self-select URL
  -r, --retries=N               number of times to retry before switch to backup server (default: 5)
  -R, --retry-pause=N           time to pause between retries (default: 5)
      --user-agent              set custom user-agent string for pool
      --donate-level=N          donate level, can be reduced to 1% [1 minute in 100] (minimum) (default: 3%)

CPU backend:
      --no-cpu                  disable CPU mining backend
  -t, --threads=N               number of CPU threads, proper CPU affinity required for some optimizations.
      --cpu-affinity=N          set process affinity to CPU core(s), mask 0x3 for cores 0 and 1
  -v, --av=N                    algorithm variation, 0 auto select
      --cpu-priority=N          set process priority (0 idle, 2 normal to 5 highest)
      --cpu-max-cpu-usage=N     set maximum CPU usage (in percentage) on all used threads
      --cpu-max-threads-hint=N  maximum CPU threads count (in percentage) hint for autoconfig
      --cpu-memory-pool=N       number of 2 MB pages for persistent memory pool, -1 (auto), 0 (disable)
      --cpu-no-yield            prefer maximum hashrate rather than system response/stability
      --cpu-force-autoconfig    force cpu autoconfig, but keeps disabled algos
      --no-huge-pages           disable huge pages support
      --hugepage-size=N         custom hugepage size in kB
      --huge-pages-jit          enable huge pages support for RandomX JIT code
      --asm=ASM                 ASM optimizations, possible values: auto, none, intel, ryzen, bulldozer
      --argon2-impl=IMPL        argon2 implementation: x86_64, SSE2, SSSE3, XOP, AVX2, AVX-512F
      --randomx-init=N          threads count to initialize RandomX dataset
      --randomx-no-numa         disable NUMA support for RandomX
      --randomx-mode=MODE       RandomX mode: auto, fast, light
      --randomx-1gb-pages       use 1GB hugepages for RandomX dataset (Linux only)
      --randomx-wrmsr=N         write custom value(s) to MSR registers or disable MSR mod (-1)
      --randomx-no-rdmsr        disable reverting initial MSR values on exit
      --randomx-cache-qos       enable Cache QoS
OpenCL backend:
      --opencl                  enable OpenCL mining backend
      --opencl-devices=N        comma separated list of OpenCL devices to use
      --opencl-platform=N       OpenCL platform index or name
      --opencl-loader=PATH      path to OpenCL-ICD-Loader (OpenCL.dll or libOpenCL.so)
      --opencl-no-cache         disable OpenCL cache
      --print-platforms         print available OpenCL platforms and exit

CUDA backend:
      --cuda                    enable CUDA mining backend
      --cuda-loader=PATH        path to CUDA plugin (xmrig-cuda.dll or libxmrig-cuda.so)
      --cuda-devices=N          comma separated list of CUDA devices to use
      --cuda-bfactor-hint=N     bfactor hint for autoconfig (0-12)
      --cuda-bsleep-hint=N      bsleep hint for autoconfig
      --no-nvml                 disable NVML (NVIDIA Management Library) support

API:
      --api-worker-id=ID        custom worker-id for API
      --api-id=ID               custom instance ID for API
      --http-host=HOST          bind host for HTTP API (default: 127.0.0.1)
      --http-port=N             bind port for HTTP API
      --http-access-token=T     access token for HTTP API
      --http-no-restricted      enable full remote access to HTTP API (only if access token set)

TLS:
      --tls-gen=HOSTNAME        generate TLS certificate for specific hostname
      --tls-cert=FILE           load TLS certificate chain from a file in the PEM format
      --tls-cert-key=FILE       load TLS certificate private key from a file in the PEM format
      --tls-dhparam=FILE        load DH parameters for DHE ciphers from a file in the PEM format
      --tls-protocols=N         enable specified TLS protocols, example: "TLSv1 TLSv1.1 TLSv1.2 TLSv1.3"
      --tls-ciphers=S           set list of available ciphers (TLSv1.2 and below)
      --tls-ciphersuites=S      set list of available TLSv1.3 ciphersuites

CC feature:
      --cc-disabled                 disable CC Client feature
      --cc-url=URL                  url of the CC Server
      --cc-http-proxy=URL           http_proxy url to use for communication with the CC Server
      --cc-socks-proxy=URL          socks_proxy url to use for communication with the CC Server
      --cc-access-token=T           access token for CC Server
      --cc-worker-id=ID             custom worker-id for CC Server
      --cc-update-interval-s=N      status update interval in seconds (default: 10 min: 1)
      --cc-retries-to-failover=N    retries before we failover to alternate CC Server (default: 5 min: 1)
      --cc-use-tls                  enable tls encryption for CC communication
      --cc-use-remote-logging       enable remote logging on CC Server
      --cc-upload-config-on-start   upload current miner config to CC Server on startup
      --cc-reboot-cmd=CMD           command/bat to execute to Reboot miner machine

Logging:
  -S, --syslog                  use system log for output messages
  -l, --log-file=FILE           log all output to a file
      --print-time=N            print hashrate report every N seconds
      --health-print-time=N     print health report every N seconds
      --no-color                disable colored output
      --verbose                 verbose output

Misc:
  -c, --config=FILE             load a JSON-format configuration file
  -B, --background              run the miner in the background
  -V, --version                 output version information and exit
  -h, --help                    display this help and exit
      --dry-run                 test configuration and exit
      --export-topology         export hwloc topology to a XML file and exit
      --pause-on-battery        pause mine on battery power
      --pause-on-active=N       pause mine when the user is active (resume after N seconds of last activity)
      --no-dmi                  disable DMI/SMBIOS reader
```

## Common Issues
### XMRigMiner
* XMRigMiner is just the worker, it is not designed to work standalone. Please start **XMRigDaemon** instead.

### Windows only: DLL error on starting
* Make sure that you installed latest Visual C++ Redistributable for Visual Studio 2015. Can be downloaded here: [microsoft.com](https://www.microsoft.com/de-de/download/details.aspx?id=48145)

### Linux only: Background mode
* The `--background` option will only work properly for the XMRigServer. But there is a simple workaround for the XMRigDaemon process. Just append an `&` to the command and it will run smoothly in the background.

  `./xmrigDaemon --config=my_config_cc.json &` or you just use `screen`


### HUGE PAGES unavailable (Windows)
* Run XMRigDaemon as Administrator.
* On Windows it automatically enables SeLockMemoryPrivilege for current user, but reboot or sign out still required. [Manual instruction](https://msdn.microsoft.com/en-gb/library/ms190730.aspx).

### HUGE PAGES unavailable (Linux)
* Before starting XMRigDaemon set huge pages

  `sudo sysctl -w vm.nr_hugepages=128`


## Donations
* Minimum 1% (1 minutes in 100 minutes) can be set via config or command line option `--donate-level`.

##### BenDroid (XMRigCC):
XMR:  `4BEn3sSa2SsHBcwa9dNdKnGvvbyHPABr2JzoY7omn7DA2hPv84pVFvwDrcwMCWgz3dQVcrkw3gE9aTC9Mi5HxzkfF9ev1eH`

BTC:  `3Gwq9tveCZtLAiXX7mxhjbrh38GPx1iXdB`

ETH:  `0x799611a12F196848967E9002B7bF1d01872D88F8`


## Contact
* ben [at] graef.in
* [telegram](https://t.me/XMRigCC)
* [discord](https://discord.gg/r3rCKTB)
* [twitter](https://twitter.com/XMRigCC)
* [reddit](https://www.reddit.com/user/BenDr0id/)
