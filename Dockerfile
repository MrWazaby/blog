# syntax=docker/dockerfile:1
FROM alpine:3.22 AS build
RUN apk add --no-cache ca-certificates git jq \
    && RELEASE="$(wget -qO- https://api.github.com/repos/gohugoio/hugo/releases/latest)" \
    && HUGO_VERSION="$(echo "$RELEASE" | jq -r .tag_name | tr -d 'v')" \
    && ASSET="hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz" \
    && HUGO_SHA256="$(echo "$RELEASE" | jq -r --arg a "$ASSET" '.assets[] | select(.name == $a) | .digest' | cut -d: -f2)" \
    && wget -q "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/${ASSET}" \
    && echo "${HUGO_SHA256}  ${ASSET}" | sha256sum -c - \
    && tar -xzf "$ASSET" -C /usr/local/bin hugo \
    && rm "$ASSET" \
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
