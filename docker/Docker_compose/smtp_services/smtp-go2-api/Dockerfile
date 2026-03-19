FROM golang:1.24-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY main.go .
RUN go build -o smtp-go2-api .

FROM alpine:latest
WORKDIR /app
COPY --from=builder /app/smtp-go2-api .
CMD ["./smtp-go2-api"]