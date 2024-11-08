// Package main handles image resizing by reading a PNG image from stdin and writing a PNG image to stdout.
package main

import (
	"fmt"
	"io"
)

func encode(widthParam string, r io.Reader, w io.Writer) error {
	i, err := NewImage(widthParam, r)
	if err != nil {
		return fmt.Errorf("calling NewX(): %w", err)
	}

	return i.Encode(w)
}
