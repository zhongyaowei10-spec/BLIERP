FROM node:20-bookworm-slim AS builder
WORKDIR /build
ARG NPM_REGISTRY=https://registry.npmjs.org
ENV NODE_OPTIONS="--openssl-legacy-provider --max-old-space-size=3072"
COPY jshERP-web/package.json ./
RUN --mount=type=cache,target=/yarn-cache \
    yarn install --registry "$NPM_REGISTRY" --cache-folder /yarn-cache --network-timeout 180000 --non-interactive --ignore-engines
COPY jshERP-web/ ./
RUN yarn build && test -s dist/index.html

FROM nginx:stable-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /build/dist/ /usr/share/nginx/html/
RUN nginx -t
EXPOSE 80
