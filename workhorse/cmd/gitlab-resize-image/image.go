package main

import (
	"fmt"
	"image"
	"image/png"
	"io"
	"math"
	"strconv"

	_png "gitlab.com/gitlab-org/gitlab/workhorse/cmd/gitlab-resize-image/png"
	"golang.org/x/image/draw"
)

type Image struct {
	Source         image.Image
	RequestedWidth int
}

func NewImage(widthParam string, r io.Reader) (Image, error) {
	i := Image{}

	requestedWidth, err := strconv.Atoi(widthParam)
	if err != nil {
		return i, fmt.Errorf("converting widthParam: %w", err)
	}
	i.RequestedWidth = requestedWidth

	pngReader, err := _png.NewReader(r)
	if err != nil {
		return i, fmt.Errorf("construct PNG reader: %w", err)
	}

	src, _, err := image.Decode(pngReader)
	if err != nil {
		return i, fmt.Errorf("decode: %w", err)
	}
	i.Source = src

	return i, nil
}

func (i Image) Encode(w io.Writer) error {
	ratio := (float64)(i.Source.Bounds().Max.Y) / (float64)(i.Source.Bounds().Max.X)
	height := int(math.Round(float64(i.RequestedWidth) * ratio))
	dst := image.NewRGBA(image.Rect(0, 0, i.RequestedWidth, height))
	draw.ApproxBiLinear.Scale(dst, dst.Rect, i.Source, i.Source.Bounds().Bounds(), draw.Over, nil)

	return png.Encode(w, dst)
}
