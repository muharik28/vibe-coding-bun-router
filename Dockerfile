# Stage 1: Builder
FROM golang:alpine AS builder

# install git for fetching dependencies
RUN apk update && apk add --no-cache git

WORKDIR /app

# copy dependency files first for better caching
COPY go.mod go.sum ./
RUN go mod download

# copy the rest of the source code
COPY . .

# build the binary
RUN CGO_ENABLED=0 GOOS=linux go build -o binary main.go

# Stage 2: Runner
FROM alpine:latest

# add ca-certificates for potential HTTPS requests
RUN apk --no-cache add ca-certificates

WORKDIR /root/

# copy only the binary from the builder stage
COPY --from=builder /app/binary .

# expose the application port
EXPOSE 9999

# set the entry point
ENTRYPOINT ["./binary"]