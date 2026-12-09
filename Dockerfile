# syntax=docker/dockerfile:1
FROM klakegg/hugo:ext-alpine AS build
WORKDIR /src
COPY . .
RUN apk add --no-cache git \
    && git submodule update --init --recursive \
    && hugo --minify

FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY --from=build /src/public /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 8080
STOPSIGNAL SIGQUIT
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
