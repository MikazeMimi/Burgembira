## Container Restart Persistence

### Objective

Verify that stopping and restarting Docker containers does not cause loss of application data.

### Procedure

1. Verified menu data existed before restart.
2. Executed:

```bash
docker compose down
docker compose up -d
```

3. Accessed API and verified menu data remained available.

### Result

PostgreSQL volume preserved all existing application data after container restart.

### Status

✅ Verified