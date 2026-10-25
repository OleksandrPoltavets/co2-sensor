#!/usr/bin/env python3
"""Print every live value of the office node over its ESPHome API (40 s of states).

macOS blocks the uv Python from the LAN ("No route to host"), but not nc, so relay
the API port through nc on localhost first (from co2-sensor/):
  mkfifo build/relay
  (nc -l 127.0.0.1 16053 < build/relay | nc co2-office.local 6053 > build/relay) &
  ~/.local/share/uv/tools/esphome/bin/python -I bench/api-states.py secrets.yaml
The relay serves one connection, then ends.
"""
import asyncio
import re
import sys

from aioesphomeapi import APIClient


async def main(secrets):
    key = re.search(r'^co2_office_api_key:\s*"?([^"\s]+)', open(secrets).read(), re.M).group(1)
    client = APIClient("127.0.0.1", 16053, None, noise_psk=key)
    await client.connect(login=True)
    entities, _ = await client.list_entities_services()
    names = {e.key: e.name for e in entities}
    seen = {}
    client.subscribe_states(lambda s: seen.__setitem__(names.get(s.key, s.key), getattr(s, "state", None)))
    await asyncio.sleep(40)
    for name in sorted(seen, key=str):
        print(f"{name}: {seen[name]}")
    await client.disconnect()


asyncio.run(main(sys.argv[1]))
