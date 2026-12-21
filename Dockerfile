FROM alpine:3.25

RUN apk add --no-cache ca-certificates

RUN set -eux; \
# https://github.com/distribution/distribution/releases
	version='3.1.5'; \
	apkArch="$(apk --print-arch)"; \
	case "$apkArch" in \
		x86_64)  arch='amd64';   sha256='7f3a513972b879e16d3dda6f95699b71504c953f27516894c76c025472c1808b' ;; \
		aarch64) arch='arm64';   sha256='05ca795bba490ffa4bd263282f208561432d4476c66282ce33f0e74792f4c8d2' ;; \
		armhf)   arch='armv6';   sha256='5f8480f0d4d104962ad769f2a2bc55b1facc6753da7c79c5b409403dcf52a199' ;; \
		armv7)   arch='armv7';   sha256='5afc0be9eacdc1282767be6eb216975779c7688e8cc5f567abbad23730fc9e5f' ;; \
		ppc64le) arch='ppc64le'; sha256='166d25bb9828255e7842c3c8f834f62f47f6614c7853e6931767129d60f716f6' ;; \
		s390x)   arch='s390x';   sha256='40fc37740217c5710021c103dea7696032713816c90bba695528ace45123008f' ;; \
		riscv64) arch='riscv64'; sha256='f5135606d101ae41dbc991e63c475aa0b0075e4093b190543efe8850cf36584c' ;; \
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
