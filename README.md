# stashapp-prometheus-exporter

[![Test](https://github.com/evolite/stashapp-prometheus-exporter/actions/workflows/test.yml/badge.svg)](https://github.com/evolite/stashapp-prometheus-exporter/actions/workflows/test.yml) [![CodeQL](https://github.com/evolite/stashapp-prometheus-exporter/actions/workflows/github-code-scanning/codeql/badge.svg)](https://github.com/evolite/stashapp-prometheus-exporter/actions/workflows/github-code-scanning/codeql) [![Dependabot enabled](https://img.shields.io/badge/Dependabot-enabled-brightgreen?logo=dependabot)](https://github.com/evolite/stashapp-prometheus-exporter/security) [![License](https://img.shields.io/github/license/evolite/stashapp-prometheus-exporter)](https://github.com/evolite/stashapp-prometheus-exporter/blob/main/LICENSE)

Prometheus exporter for [Stash](https://stashapp.cc) — exposes library stats, play history, performer demographics, and more as Prometheus metrics.

## Quickstart

### Docker / Podman

```sh
docker run -d \
  --name stash-exporter \
  -e STASH_GRAPHQL_URL=http://stash:9999/graphql \
  -e STASH_API_KEY=your_api_key \
  -p 10066:10066 \
  ghcr.io/evolite/stashapp-prometheus-exporter:latest
```

Metrics will be available at `http://localhost:10066/metrics`.

### Image tags

| Tag | Follows |
|---|---|
| `:latest` | the newest 1.x release for now. It moves to v2 later, announced in a release note |
| `:1` | the newest 1.x release: no breaking changes |
| `:1.4` | the newest 1.4.x release: fixes only |
| `:v1.4.2` | exactly that release |

**v2 is coming, and it renames most metrics and changes the default port.** `:latest` stays on v1 when v2 is released,
so nothing breaks by itself. To stay on v1 for good, use `:1`.

### Compose

Copy `podman-compose-example.yml`, fill in your `STASH_API_KEY`, and run:

```sh
podman-compose -f podman-compose-example.yml up -d
```

### Prometheus config

Add a scrape job to your `prometheus.yml`:

```yaml
scrape_configs:
  - job_name: stash
    static_configs:
      - targets: ['stash-exporter:10066']
```

See `prometheus-example.yml` for a full example.

The exporter asks Stash for fresh data when Prometheus scrapes it, so a scrape takes as long as Stash needs to answer.
Prometheus gives up after `scrape_timeout` (default `10s`). On a large library, where you raise `STASH_TIMEOUT_SECONDS`,
raise `scrape_timeout` as well, and keep it below `scrape_interval`:

```yaml
  - job_name: stash
    scrape_interval: 60s
    scrape_timeout: 50s
```

Check `stash_exporter_scrape_duration_seconds` to see how long your scrapes take.

## Configuration

| Variable | Default | Description |
|---|---|---|
| `STASH_GRAPHQL_URL` | `http://stash:9999/graphql` | Stash GraphQL endpoint |
| `STASH_API_KEY` | — | Stash API key (Settings → Security) |
| `STASH_TIMEOUT_SECONDS` | `10` | Read timeout for Stash GraphQL queries. Raise it for large libraries, where fetching all scenes can take longer. The image query keeps its own 600 s timeout. If you raise it, raise `scrape_timeout` in Prometheus too (see below) |
| `EXPORTER_LISTEN_PORT` | `10066` | Port to expose `/metrics` on |
| `LOG_LEVEL` | `INFO` | Python log level |

## Metrics

See [METRICS_v2.md](METRICS_v2.md) for the full list of exported metrics, and [METRICS.md](METRICS.md) for v1.

Coming from v1? [MIGRATING.md](MIGRATING.md) lists every renamed metric and has a `sed` command that updates your
dashboards and alerts.

## Grafana

An **opinionated** dashboard is provided in two versions. Treat it as a starting point or use it as is.

- `dashboards/stashapp-overview.json`: for exporter v2.
- `dashboards/stashapp-overview-v1-v2.json`: for v1, and for moving from v1 to v2. It reads the v2 names and falls back
  to the v1 names, so graphs carry on across the upgrade. Once Prometheus no longer holds v1 data, import the v2 one
  over it.

Both have the same dashboard ID, so importing one replaces the other.

- Sections are ordered by how often they are likely to be checked: **Health**, **Library Overview**, **Engagement & Playback**,
  **Library Curation**, **Playtime Patterns**, **Scene Quality**, **Performer Demographics**.
- It is deliberately library-focused: it does not show per-performer favourites or rankings.
- Import via Dashboards → Import in Grafana and pick your Prometheus data source when asked.
- The Health tile matches any scrape job named `stash*` (the example `prometheus-example.yml` uses `stashapp`).
- Built and used on Grafana 13.2

<img width="2012" height="1234" alt="image" src="https://github.com/user-attachments/assets/b39de60c-3ad8-4e1c-b040-1e8210b31244" />


## Source

[github.com/evolite/stashapp-prometheus-exporter](https://github.com/evolite/stashapp-prometheus-exporter)
