// Package transformers provides shared utilities for artifact transformers
package transformers

import (
	"context"
	"io"

	"gitlab.com/gitlab-org/labkit/log"
)

// TransformLogger helps track and log artifact transformation metrics
type TransformLogger struct {
	artifactType string
	inputSize    int64
	outputSize   int64
}

// NewTransformLogger creates a new logger for tracking artifact transformation
func NewTransformLogger(artifactType string, inputSize int64) *TransformLogger {
	return &TransformLogger{
		artifactType: artifactType,
		inputSize:    inputSize,
	}
}

// LogStart logs the beginning of transformation processing
func (tl *TransformLogger) LogStart(ctx context.Context) {
	log.WithContextFields(ctx, log.Fields{
		tl.artifactType + "_original_size_bytes": tl.inputSize,
		tl.artifactType + "_processing":          true,
	}).Info("cached incoming " + tl.artifactType + " file for processing")
}

// LogComplete logs the completion of transformation with size metrics
func (tl *TransformLogger) LogComplete(ctx context.Context, outputSize int64) {
	tl.outputSize = outputSize

	sizeRatio := float64(0)
	if tl.inputSize > 0 {
		sizeRatio = float64(tl.outputSize) / float64(tl.inputSize)
	}

	log.WithContextFields(ctx, log.Fields{
		tl.artifactType + "_original_size_bytes":  tl.inputSize,
		tl.artifactType + "_processed_size_bytes": tl.outputSize,
		tl.artifactType + "_size_ratio":           sizeRatio,
		tl.artifactType + "_size_change_bytes":    tl.outputSize - tl.inputSize,
		tl.artifactType + "_processing":           true,
	}).Info("completed " + tl.artifactType + " file transformation")
}

// CountingWriter wraps an io.Writer and counts the number of bytes written
type CountingWriter struct {
	Writer io.Writer
	Count  int64
}

// Write implements io.Writer interface while counting bytes
func (cw *CountingWriter) Write(p []byte) (int, error) {
	n, err := cw.Writer.Write(p)
	cw.Count += int64(n)
	return n, err
}
