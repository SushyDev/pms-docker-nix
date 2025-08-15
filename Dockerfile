FROM nixos/nix:latest AS builder

WORKDIR /tmp

COPY flake.nix flake.lock ./
COPY plexmediaserver.deb ./

RUN nix \
	--extra-experimental-features "nix-command flakes" \
	--option filter-syscalls false \
	--option substituters https://cache.nixos.org \
	build . \
	--out-link /tmp/result

RUN mkdir /tmp/nix-store-closure
RUN cp -R $(nix-store -qR /tmp/result/) /tmp/nix-store-closure

RUN mkdir /tmp/tmp /tmp/config /tmp/transcode /tmp/data

FROM alpine:latest

COPY --from=builder /tmp/nix-store-closure /nix/store
COPY --from=builder /tmp/tmp /tmp
COPY --from=builder /tmp/config /config
COPY --from=builder /tmp/transcode /transcode
COPY --from=builder /tmp/data /data
COPY ./BigBuckBunny.mp4 /data/BigBuckBunny.mp4

EXPOSE 32400/tcp 8324/tcp 32469/tcp 1900/udp 32410/udp 32412/udp 32413/udp 32414/udp

VOLUME /config /transcode

ENV HOME="/config"
ENV LD_LIBRARY_PATH=""

CMD ["/nix/store/bin/plexmediaserver"]
