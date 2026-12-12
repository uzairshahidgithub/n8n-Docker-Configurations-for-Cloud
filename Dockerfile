# Stage 1: Get the apk package manager from a fresh Alpine image
FROM alpine:latest AS alpine

# Stage 2: Build your custom n8n image
FROM n8nio/n8n:latest

# Copy apk and its libraries from the Alpine stage
COPY --from=alpine /sbin/apk /sbin/apk
COPY --from=alpine /usr/lib/libapk.so* /usr/lib/

# Switch to root to install packages
USER root

# Install Chromium and its dependencies using apk
RUN apk add --no-cache \
    chromium \
    nss \
    freetype \
    harfbuzz \
    ca-certificates \
    ttf-freefont \
    nodejs \
    yarn

# Tell Puppeteer to use the system-installed Chromium
ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true
ENV PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium

# Switch back to the default n8n user
USER node
