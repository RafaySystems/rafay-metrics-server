# Update the base image in Makefile when updating golang version. This has to
# be pre-pulled in order to work on GCB.
FROM --platform=$BUILDPLATFORM golang:1.25.13 as build

WORKDIR /go/src/sigs.k8s.io/metrics-server
COPY go.mod .
COPY go.sum .
RUN go mod download

COPY pkg pkg
COPY cmd cmd
COPY Makefile Makefile

ARG TARGETARCH
ARG LDFLAGS=-w -X k8s.io/client-go/pkg/version.gitVersion=v0.7.4
RUN GOARCH=$TARGETARCH GOOS=linux CGO_ENABLED=0 go build -mod=readonly -trimpath -ldflags "$LDFLAGS" sigs.k8s.io/metrics-server/cmd/metrics-server

FROM gcr.io/distroless/static:latest
COPY --from=build /go/src/sigs.k8s.io/metrics-server/metrics-server /
USER 65534
ENTRYPOINT ["/metrics-server"]
