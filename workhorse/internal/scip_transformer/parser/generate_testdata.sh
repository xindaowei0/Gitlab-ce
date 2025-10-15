#!/bin/bash
set -e

# Script to generate SCIP test data for workhorse parser tests
# This creates a minimal SCIP index from a subset of the workhorse codebase

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TESTDATA_DIR="$SCRIPT_DIR/testdata"
WORKHORSE_ROOT="$(cd "$SCRIPT_DIR/../../../../.." && pwd)"

echo "Generating SCIP test data..."
echo "Script dir: $SCRIPT_DIR"
echo "Testdata dir: $TESTDATA_DIR"
echo "Workhorse root: $WORKHORSE_ROOT"

# Check if scip-go is installed
if ! command -v scip-go &> /dev/null; then
    echo "scip-go not found. Installing..."
    go install github.com/sourcegraph/scip-go/cmd/scip-go@latest

    # Add GOPATH/bin to PATH if not already there
    export PATH="$(go env GOPATH)/bin:$PATH"

    if ! command -v scip-go &> /dev/null; then
        echo "Error: Failed to install scip-go"
        exit 1
    fi
fi

echo "Using scip-go: $(which scip-go)"

# Create testdata directory
mkdir -p "$TESTDATA_DIR"

# Create a temporary directory with a small Go module to index
TEMP_MODULE="$TESTDATA_DIR/temp_module"
rm -rf "$TEMP_MODULE"
mkdir -p "$TEMP_MODULE"

# Create a simple test Go file
cat > "$TEMP_MODULE/main.go" <<'GOEOF'
package main

import "fmt"

// HelloWorld prints a greeting message
func HelloWorld() string {
	return "Hello, World!"
}

// Add adds two numbers together
func Add(a, b int) int {
	return a + b
}

func main() {
	message := HelloWorld()
	fmt.Println(message)

	result := Add(1, 2)
	fmt.Printf("1 + 2 = %d\n", result)
}
GOEOF

# Create another test file
cat > "$TEMP_MODULE/util.go" <<'GOEOF'
package main

// Multiply multiplies two numbers
func Multiply(x, y int) int {
	return x * y
}

// Greet returns a personalized greeting
func Greet(name string) string {
	return "Hello, " + name + "!"
}
GOEOF

# Create a simple go.mod for the test module
cat > "$TEMP_MODULE/go.mod" <<EOF
module example.com/test

go 1.23
EOF

cd "$TEMP_MODULE"

# Run go mod tidy to resolve dependencies
echo "Resolving dependencies..."
go mod tidy

# Generate SCIP index
echo "Generating SCIP index..."
scip-go --output=index.scip

if [ ! -f "index.scip" ]; then
    echo "Error: Failed to generate index.scip"
    exit 1
fi

echo "SCIP index generated: $(du -h index.scip)"

# Create ZIP file
cd "$TESTDATA_DIR"
rm -f index.scip.zip
zip -q index.scip.zip temp_module/index.scip

# Move the scip file to the root of the zip (matching expected structure)
unzip -q -o index.scip.zip
mv temp_module/index.scip .
zip -q -o index.scip.zip index.scip
rm -f index.scip

echo "Created: $TESTDATA_DIR/index.scip.zip"
ls -lh "$TESTDATA_DIR/index.scip.zip"

echo ""
echo "✓ SCIP test data generated successfully!"
echo ""
echo "To update expected test outputs:"
echo "  1. Run: go test -v ./internal/scip_transformer/parser"
echo "  2. Review the generated output in the test temp directory"
echo "  3. Copy desired outputs to testdata/expected/lsif/"
