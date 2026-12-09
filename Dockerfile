FROM alpine:3.25

RUN apk add --no-cache ca-certificates

RUN set -eux; \
# https://github.com/distribution/distribution/releases
	version='3.1.4'; \
	apkArch="$(apk --print-arch)"; \
	case "$apkArch" in \
		x86_64)  arch='amd64';   sha256='e8bca42afb26203cab3c82dff2fafdc043d8d7e58e01171fa1726162a4f7d24e' ;; \
		aarch64) arch='arm64';   sha256='5354f954868bf14072f9720d284fa52329ac281339ef427ba844d416935f1bc6' ;; \
		armhf)   arch='armv6';   sha256='aa5a20f84d30a1262a1d8e7e055dcbaba5ad6563e1938e959ac30711f49fc3fa' ;; \
		armv7)   arch='armv7';   sha256='b05aada64e6a5491e37bb8fb8346c7536a6a16d9ae40d39f7d249d43117c2317' ;; \
		ppc64le) arch='ppc64le'; sha256='8025505cd5951afda9c001d633902c394692a2fbaa48a3b31abc5dec6915af37' ;; \
		s390x)   arch='s390x';   sha256='3fed8bc3fd31493a1ede56708fc94f128dc89713a2642c1a9b2ffdb375159448' ;; \
		riscv64) arch='riscv64'; sha256='e7ee8c9290af051b73cde5ba01969d5a3d35f48fc3cb3a3bbdd76c1bb0f23f31' ;; \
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
