FROM alpine:3.24

RUN apk add --no-cache ca-certificates

RUN set -eux; \
# https://github.com/distribution/distribution/releases
	version='3.1.3'; \
	apkArch="$(apk --print-arch)"; \
	case "$apkArch" in \
		x86_64)  arch='amd64';   sha256='f5aab6783c3cadcb8b9631a21455d7fd5c51cc19beccdac810231c39cc6c12be' ;; \
		aarch64) arch='arm64';   sha256='4dedb612b0efc4f73aad69fe767fd9c912a91e7f40c0dd92e71ecc2c11963f32' ;; \
		armhf)   arch='armv6';   sha256='64105cb543ac376b37877805fcd7c37eaeba16f135bdefa0195441d2a56a80fc' ;; \
		armv7)   arch='armv7';   sha256='6bdd266783e4f00d0002d605ad6f3f82f3db337ff7bc3008ccb701e9ec964c1a' ;; \
		ppc64le) arch='ppc64le'; sha256='24796bf0f01abe74998a812ea794dcb703bf6ac27de4fdee00a5906ddb93924c' ;; \
		s390x)   arch='s390x';   sha256='4c6a0abbadb9445e935a35e3b129ba5c500f228eafe62d2dc881d1d64656efc5' ;; \
		riscv64) arch='riscv64'; sha256='38619c12b1f15c9d52318a76b430521b802e142f250e8152d92a59a0a95f0ade' ;; \
		*) echo >&2 "error: unsupported architecture: $apkArch"; exit 1 ;; \
	esac; \
	wget -O registry.tar.gz "https://github.com/distribution/distribution/releases/download/v${version}/registry_${version}_linux_${arch}.tar.gz"; \
	echo "$sha256 *registry.tar.gz" | sha256sum -c -; \
	tar --extract --verbose --file registry.tar.gz --directory /bin/ registry; \
	rm registry.tar.gz; \
	registry --version

COPY ./config-example.yml /etc/distribution/config.yml

ENV OTEL_TRACES_EXPORTER=none

VOLUME ["/var/lib/registry"]
EXPOSE 5000

COPY entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]

CMD ["/etc/distribution/config.yml"]
