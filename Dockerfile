# syntax=docker/dockerfile:1

FROM node:22-alpine@sha256:83d923b3c7447fd998cbada9d918d67f64efc7375a104f4ce681f0e8cd496400 AS build

WORKDIR /app

COPY package.json package-lock.json ./

# none of the dependencies need their install scripts
RUN npm ci --ignore-scripts --no-audit --no-fund

COPY tsconfig.json ./
COPY src ./src

RUN npm run build \
    && npm prune --omit=dev --ignore-scripts --no-audit --no-fund

FROM node:22-alpine@sha256:83d923b3c7447fd998cbada9d918d67f64efc7375a104f4ce681f0e8cd496400

LABEL org.opencontainers.image.title="chain-indexer" \
      org.opencontainers.image.licenses="AGPL-3.0-only"

ENV NODE_CONFIG_DIR=/app/config

# drop package managers not needed at runtime
RUN apk upgrade --no-cache \
    && apk del --no-cache apk-tools ssl_client \
    && rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
        /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack \
        /opt/yarn-v* /usr/local/bin/yarn /usr/local/bin/yarnpkg

WORKDIR /app

COPY --from=build /app/package.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY config/default.json ./config/default.json
COPY --chmod=0755 entrypoint.sh ./entrypoint.sh

# working directory for the files created at runtime (.mnemonic, .mainaddress)
RUN mkdir -p /var/lib/chain-indexer && chown node:node /var/lib/chain-indexer

USER node

WORKDIR /var/lib/chain-indexer

ENTRYPOINT ["/app/entrypoint.sh"]
