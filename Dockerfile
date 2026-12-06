# Two-stage build: compile the release binary, then ship it on a slim base.
#
# TUI (needs a TTY):
#   docker build -t buddy .
#   docker run -it --rm -v buddy-data:/data buddy
#
# Non-interactive modes work headless, e.g.:
#   docker run --rm buddy status
#   docker run --rm buddy run -- ls
FROM rust:1 AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN cargo build --release

FROM debian:bookworm-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/target/release/buddy /usr/local/bin/buddy

# State lives under BUDDY_HOME; mount a volume there to keep your buddy
# between runs. TLS (the ai/ask/agent modes) needs CA certs, installed above.
ENV BUDDY_HOME=/data
VOLUME /data

ENTRYPOINT ["buddy"]
CMD ["ui"]
