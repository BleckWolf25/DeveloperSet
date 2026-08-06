.PHONY: all fmt lint test build clean

all: fmt lint test build

# Format Go code
fmt:
	gofmt -s -w .

# Lint Go code with go vet and golangci-lint if installed
lint:
	go vet ./...
	@if command -v golangci-lint >/dev/null 2>&1; then \
		golangci-lint run; \
	fi

# Run unit tests
test:
	go test -v ./...

# Build binary
build:
	go build -o developerset .

# Clean build artifacts
clean:
	rm -f developerset developerset.exe
