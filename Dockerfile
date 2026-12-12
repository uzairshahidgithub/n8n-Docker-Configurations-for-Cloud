# ---------------------------------------------------------------------------
# Stage 1: provide the apk package manager
# The official n8n image ships /etc/apk and libapk.so but strips /sbin/apk,
# so we copy a matching apk binary from the same Alpine release (v3.22).
# ---------------------------------------------------------------------------
FROM alpine:3.22 AS apk-stage

# ---------------------------------------------------------------------------
# Stage 2: n8n v2.8.3 (reverse-proxy 404 regression workaround)
# ---------------------------------------------------------------------------
FROM n8nio/n8n:2.8.3

USER root

COPY --from=apk-stage /sbin/apk /sbin/apk
COPY --from=apk-stage /usr/lib/libapk.so* /usr/lib/

# Install Chromium and its runtime dependencies (Alpine, not Debian)
RUN apk add --no-cache \
    chromium \
    nss \
    freetype \
    harfbuzz \
    ca-certificates \
    ttf-freefont

# Tell Puppeteer / whatsapp-web.js to use the system Chromium
ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true \
    PUPPETEER_SKIP_DOWNLOAD=true \
    PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium

# Memory tuning for Render Free Tier (512 MB RAM)
ENV NODE_OPTIONS="--max-old-space-size=400"

# Pre-install the WhatsApp community node into the image so it survives
# redeploys on hosts without a persistent disk.
# n8n scans ~/.n8n/custom/node_modules at boot (community packages installed
# via the UI land in ~/.n8n/nodes and are only loaded if they are also
# registered in the database, which does not survive on the free tier).
USER node
RUN mkdir -p /home/node/.n8n/custom \
    && cd /home/node/.n8n/custom \
    && npm init -y > /dev/null \
    && npm install --no-audit --no-fund --omit=dev \
        @salmaneelidrissi/n8n-nodes-whatsapp-web
