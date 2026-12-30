# syntax=docker/dockerfile:1

FROM node:22-bookworm-slim@sha256:c88745c2d38bc82ba20d2bdfdb18423b1d2b8968dbcfc6dbae140044ed14b31e AS node
FROM clojure:temurin-21-tools-deps-1.12.6.1673-bookworm-slim AS build

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm

COPY ./ /usr/app

WORKDIR /usr/app

RUN npm install
RUN npm run release

FROM caddy:2.10.0-alpine AS run

COPY --from=build /usr/app/public /usr/share/caddy
COPY Caddyfile /etc/caddy/Caddyfile
