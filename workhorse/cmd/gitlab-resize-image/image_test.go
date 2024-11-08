// Package main handles image resizing by reading a PNG image from stdin and writing a PNG image to stdout.
package main

import (
	"io"
	"os"
	"strconv"
	"testing"

	"github.com/stretchr/testify/require"
)

func Test_NewImage(t *testing.T) {
	requestedWidth := "50"
	requestedWidthAsInt, err := strconv.Atoi(requestedWidth)
	require.Nil(t, err)

	testFile := "../../testdata/image.png"
	r, err := os.Open(testFile)
	require.Nil(t, err)

	badTestFile := "../../testdata/audio.mp3"
	br, err := os.Open(badTestFile)
	require.Nil(t, err)

	type args struct {
		widthParam string
		r          io.Reader
	}
	tests := []struct {
		name       string
		args       args
		wantW      string
		wantErrStr string
	}{
		{
			name:       "Bad widthParam",
			args:       args{widthParam: "@"},
			wantErrStr: "converting widthParam",
		},
		{
			name:       "Bad r",
			args:       args{widthParam: requestedWidth, r: br},
			wantErrStr: "decode: image: unknown format",
		},
		{
			name: "Good",
			args: args{widthParam: requestedWidth, r: r},
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			img, err := NewImage(tt.args.widthParam, tt.args.r)
			if tt.wantErrStr != "" {
				require.ErrorContains(t, err, tt.wantErrStr)
			} else {
				require.Equal(t, requestedWidthAsInt, img.RequestedWidth)
				require.NotNil(t, img.Source)
			}
		})
	}
}
