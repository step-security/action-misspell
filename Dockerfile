<<<<<<< 102b868b95f28df768443b2b844014d376c05883
FROM golang:1.27-alpine3.24@sha256:eb61c3873c97416fff0116553fff65d67a3549f72e11d9758849a689cdd8b523
=======
FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
>>>>>>> f94abde465858f5d35ee2d4ab55a02a00df1721d

ENV REVIEWDOG_VERSION=v0.21.3 \
    MISSPELL_VERSION=v0.8.0

RUN apk add --no-cache \
        ca-certificates \
        git \
        wget \
        curl \
        bash \
        jq

# Build reviewdog
RUN git clone --depth 1 --branch ${REVIEWDOG_VERSION} https://github.com/reviewdog/reviewdog.git /reviewdog \
    && cd /reviewdog \
    && go mod edit -require=golang.org/x/crypto@v0.45.0 \
    && go mod edit -require=golang.org/x/oauth2@v0.27.0 \
    && go mod tidy \
    && CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o reviewdog ./cmd/reviewdog \
    && mv reviewdog /usr/local/bin/reviewdog \
    && cd / \
    && rm -rf /reviewdog /go/pkg /root/.cache /root/go

# Build misspell from source
RUN git clone --depth 1 --branch ${MISSPELL_VERSION} https://github.com/golangci/misspell.git /misspell \
    && cd /misspell \
    && go mod edit -go=1.25 \
    && go mod tidy \
    && CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o /usr/local/bin/misspell ./cmd/misspell \
    && cd / \
    && rm -rf /misspell /go/pkg /root/.cache /root/go

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
