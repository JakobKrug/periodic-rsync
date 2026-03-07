# periodic-rsync

A Docker container that periodically runs one or more rsync tasks on a cron schedule.

## Configuration

### Multiple tasks (recommended)

Define tasks using numbered environment variables. Each task has its own source, destination, and cron schedule:

| Variable | Description |
|---|---|
| `TASK_N_SOURCE` | rsync source path (e.g. `user@host:/path/`) |
| `TASK_N_DEST` | Local destination path (e.g. `/data/backups/`) |
| `TASK_N_CRON_TIMER` | Cron expression (e.g. `0 * * * *`) |

Replace `N` with a sequential integer starting at 1.

```yaml
environment:
  - TASK_1_SOURCE=user@your-server-ip:/path/to/backups/
  - TASK_1_DEST=/data/backups/
  - TASK_1_CRON_TIMER=0 * * * *
  - TASK_2_SOURCE=user@your-server-ip:/path/to/other/
  - TASK_2_DEST=/data/other/
  - TASK_2_CRON_TIMER=30 * * * *
```

### Single task (legacy)

For a single task, you can use the original `SOURCE` and `CRON_TIMER` variables. The destination defaults to `/data/`.

```yaml
environment:
  - SOURCE=user@your-server-ip:/path/to/backups/
  - CRON_TIMER=0 * * * *
```

## SSH Key

Mount your private key as `/tmp/private_key` (read-only):

```yaml
volumes:
  - ./private_key:/tmp/private_key:ro
```
