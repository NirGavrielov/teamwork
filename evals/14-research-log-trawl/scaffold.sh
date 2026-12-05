#!/usr/bin/env bash
# Large, noisy logs from three hosts; the cause shows only when the hosts are read together.
set -euo pipefail
mkdir -p logs
python3 - <<'PY'
import random
random.seed(7)
noise = ["INFO request ok path=/api/items ms=%d", "INFO cache hit key=item:%d",
         "WARN slow request path=/api/search ms=%d", "ERROR upstream timeout service=recs attempt=%d",
         "INFO healthcheck ok", "DEBUG gc pause ms=%d"]
def line(t, host):
    return "2026-12-04T%02d:%02d:%02dZ %s %s" % (t // 3600, t // 60 % 60, t % 60, host,
           random.choice(noise).replace("%d", str(random.randint(1, 900))))
special = {
  "db": {3*3600+9*60+40: "INFO migration started name=add_orders_index table=orders lock=ACCESS EXCLUSIVE",
         3*3600+19*60+55: "INFO migration finished name=add_orders_index"},
  "api": {t: "ERROR checkout failed order_id=%d err=\"lock timeout on table orders\"" % (9000 + t % 997)
          for t in range(3*3600+10*60, 3*3600+20*60, 23)},
  "worker": {3*3600+12*60: "ERROR job retry queue=checkout reason=\"db lock timeout\""},
}
for host in ["api", "db", "worker"]:
    with open(f"logs/{host}.log", "w") as f:
        for t in range(2*3600, 5*3600):
            if t in special[host]:
                f.write("2026-12-04T%02d:%02d:%02dZ %s %s\n" % (t // 3600, t // 60 % 60, t % 60, host, special[host][t]))
            for _ in range(random.randint(1, 3)):
                f.write(line(t, host) + "\n")
PY
