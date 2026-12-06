# Ark-1 SITL: ArduCopter 4.7.2 SITL plus the Python physics bridge.
# Build: docker build -t noah-ark-sitl simulation      Run: see simulation/README.md
# amd64 downloads the official SITL binary; arm64 (e.g. Oracle Cloud's free Ampere VM) has none, so it builds the same tag from source (~20 min, once).
# No BuildKit-only features: a plain `docker build` works on older daemons and without the buildx plugin.
FROM docker.io/library/python:3.12-slim

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl; \
    arch="$(dpkg --print-architecture)"; \
    if [ "$arch" = "amd64" ]; then \
      curl -fsSL https://firmware.ardupilot.org/Copter/stable-4.7.2/SITL_x86_64_linux_gnu/arducopter -o /usr/local/bin/arducopter; \
      chmod 755 /usr/local/bin/arducopter; \
    else \
      apt-get install -y --no-install-recommends git g++ make; \
      pip install --no-cache-dir empy==3.3.4 future pexpect lxml; \
      git clone --depth 1 --branch Copter-4.7.2 --recurse-submodules --shallow-submodules \
        https://github.com/ArduPilot/ardupilot.git /ardupilot; \
      cd /ardupilot; \
      ./waf configure --board sitl --static; \
      ./waf copter; \
      cp build/sitl/bin/arducopter /usr/local/bin/arducopter; \
      rm -rf /ardupilot; \
    fi; \
    rm -rf /var/lib/apt/lists/*

COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt
WORKDIR /repo/simulation
