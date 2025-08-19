FROM golang:1.21-alpine AS builder

# Install build dependencies
RUN apk add --no-cache git make

WORKDIR /app

# Copy go mod files first for better caching
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Build frps and frpc binaries
RUN make frps frpc

# Final runtime image
FROM alpine:3.18

# Install runtime dependencies
RUN apk --no-cache add ca-certificates tzdata && \
    addgroup -g 1001 frp && \
    adduser -D -s /bin/sh -u 1001 -G frp frp

WORKDIR /app

# Copy binaries from builder
COPY --from=builder /app/bin/frps /app/bin/frpc ./
COPY --from=builder /app/conf ./conf/

# Change ownership
RUN chown -R frp:frp /app

# Switch to non-root user
USER frp

# Expose ports
EXPOSE 7000 7500

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD nc -z localhost 7000 || exit 1

# Default to running frps
ENTRYPOINT ["./frps"]
CMD ["-c", "./conf/frps.ini"]
