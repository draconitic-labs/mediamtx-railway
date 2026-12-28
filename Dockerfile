FROM docker.io/bluenviron/mediamtx:1.23.0 AS mediamtx

FROM docker.io/library/node:22-alpine AS player
RUN npm pack hls.js@1.7.5 --silent && tar -xzf hls.js-*.tgz package/dist/hls.min.js

FROM docker.io/library/caddy:2-alpine
COPY --from=mediamtx /mediamtx /usr/local/bin/mediamtx
COPY --from=player /package/dist/hls.min.js /srv/hls.js
COPY www/ /srv/
COPY mediamtx.yml Caddyfile start.sh /app/
RUN chmod +x /app/start.sh
WORKDIR /app
CMD ["/app/start.sh"]
