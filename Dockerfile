# syntax=docker/dockerfile:1

# ---- Build stage ----
FROM golang:1.22-alpine AS build
WORKDIR /src

# Cache module downloads separately from source changes
COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/falconx-examples .

# ---- Runtime stage ----
FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/falconx-examples /falconx-examples
USER nonroot:nonroot

# Usage: docker run <image> -api_key=... -secret=... -passphrase=... -example_set=rest
ENTRYPOINT ["/falconx-examples"]
