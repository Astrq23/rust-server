FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl \
 && curl -fL -o /usr/local/bin/pumpkin \
      https://github.com/pumpkin-mc/pumpkin/releases/latest/download/pumpkin-X64-Linux \
 && chmod +x /usr/local/bin/pumpkin \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /server
COPY . /server
RUN chmod +x /server/start.sh
EXPOSE 25565 19132/udp
CMD ["/server/start.sh"]
