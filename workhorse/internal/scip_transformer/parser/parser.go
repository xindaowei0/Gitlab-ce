// Package parser provides functionality for parsing SCIP indexes and transforming them to GitLab's format
package parser

import (
	"archive/zip"
	"context"
	"errors"
	"fmt"
	"io"
	"os"

	scipb "github.com/sourcegraph/scip/bindings/go/scip"
	"gitlab.com/gitlab-org/labkit/log"
	"google.golang.org/protobuf/proto"
)

var (
	// Scip contains the scip string name
	Scip = "scip"
)

// Parser is responsible for parsing SCIP data
type Parser struct {
	Index *scipb.Index
	pr    *io.PipeReader
}

// NewParser creates a new Parser instance and initializes it with the provided reader
func NewParser(ctx context.Context, r io.Reader) (io.ReadCloser, error) {
	// SCIP files need to be seekable for ZIP reading. Use a tempfile
	tempFile, err := os.CreateTemp("", Scip)
	if err != nil {
		return nil, err
	}

	defer func() { _ = tempFile.Close() }()

	if osRemoveErr := os.Remove(tempFile.Name()); osRemoveErr != nil {
		return nil, osRemoveErr
	}

	size, err := io.Copy(tempFile, r)
	if err != nil {
		return nil, err
	}
	log.WithContextFields(ctx, log.Fields{"scip_zip_cache_bytes": size}).Print("cached incoming SCIP zip on disk")

	// Open ZIP and extract SCIP file
	zr, err := zip.NewReader(tempFile, size)
	if err != nil {
		return nil, err
	}

	if len(zr.File) == 0 {
		return nil, errors.New("empty zip file")
	}

	scipFile, err := zr.File[0].Open()
	if err != nil {
		return nil, err
	}
	defer func() { _ = scipFile.Close() }()

	// Parse SCIP protobuf
	scipData, err := io.ReadAll(scipFile)
	if err != nil {
		return nil, err
	}

	index := &scipb.Index{}
	if err := proto.Unmarshal(scipData, index); err != nil {
		return nil, fmt.Errorf("failed to parse SCIP protobuf: %w", err)
	}

	pr, pw := io.Pipe()
	parser := &Parser{
		Index: index,
		pr:    pr,
	}

	go func() { _ = parser.transform(pw) }()

	return parser, nil
}

// Read reads data from the parser's pipe reader
func (p *Parser) Read(b []byte) (int, error) {
	return p.pr.Read(b)
}

// Close closes the parser and its associated resources
func (p *Parser) Close() error {
	return p.pr.Close()
}

func (p *Parser) transform(pw *io.PipeWriter) error {
	zw := zip.NewWriter(pw)

	if err := p.transformDocuments(zw); err != nil {
		_ = zw.Close()
		pw.CloseWithError(fmt.Errorf("scip parser: transform documents: %v", err))
		return err
	}

	if err := zw.Close(); err != nil {
		pw.CloseWithError(fmt.Errorf("scip parser: ZipWriter.Close: %v", err))
		return err
	}

	return pw.Close()
}
