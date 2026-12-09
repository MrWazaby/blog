# syntax=docker/dockerfile:1
FROM alpine:3.22 AS build
ARG HUGO_VERSION=0.172.0
ARG HUGO_SHA256=6c945801f805c730c37dfc6ab98a06f98bd75f105bb5f9d8ce8ad4c1b7f15034
RUN apk add --no-cache ca-certificates git \
    && wget -q "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz" \
    && echo "${HUGO_SHA256}  hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz" | sha256sum -c - \
    && tar -xzf "hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz" -C /usr/local/bin hugo \
    && rm "hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz" \
    && hugo version
WORKDIR /src
COPY . .
RUN git submodule update --init --recursive \
    && hugo --minify

FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY --from=build /src/public /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 8080
STOPSIGNAL SIGQUIT
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
