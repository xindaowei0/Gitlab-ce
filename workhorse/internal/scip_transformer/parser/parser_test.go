package parser

import (
	"archive/zip"
	"bytes"
	"context"
	"encoding/json"
	"io"
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/require"
)

func TestNewParser(t *testing.T) {
	ctx := context.Background()

	t.Run("parses valid SCIP index", func(t *testing.T) {
		filePath := "testdata/index.scip.zip"
		if _, err := os.Stat(filePath); os.IsNotExist(err) {
			t.Skip("testdata/index.scip.zip not found - run 'make generate-scip-testdata' to generate")
		}

		tmpDir := t.TempDir()
		createFiles(t, filePath, tmpDir)

		// Verify at least one output file was created
		entries, err := os.ReadDir(filepath.Join(tmpDir, "lsif"))
		require.NoError(t, err)
		require.NotEmpty(t, entries, "expected at least one output file")

		// Verify JSON structure is valid
		for _, entry := range entries {
			if !entry.IsDir() && filepath.Ext(entry.Name()) == ".json" {
				verifyJSONStructure(t, filepath.Join(tmpDir, "lsif", entry.Name()))
			}
		}
	})

	t.Run("returns error for empty zip", func(t *testing.T) {
		// Create empty zip
		buf := new(bytes.Buffer)
		zw := zip.NewWriter(buf)
		require.NoError(t, zw.Close())

		_, err := NewParser(ctx, bytes.NewReader(buf.Bytes()))
		require.Error(t, err)
		require.Contains(t, err.Error(), "empty zip file")
	})

	t.Run("returns error for invalid protobuf", func(t *testing.T) {
		// Create zip with invalid protobuf data
		buf := new(bytes.Buffer)
		zw := zip.NewWriter(buf)
		f, err := zw.Create("index.scip")
		require.NoError(t, err)
		_, err = f.Write([]byte("not a valid protobuf"))
		require.NoError(t, err)
		require.NoError(t, zw.Close())

		_, err = NewParser(ctx, bytes.NewReader(buf.Bytes()))
		require.Error(t, err)
		require.Contains(t, err.Error(), "failed to parse SCIP protobuf")
	})
}

func TestGenerate(t *testing.T) {
	filePath := "testdata/index.scip.zip"
	if _, err := os.Stat(filePath); os.IsNotExist(err) {
		t.Skip("testdata/index.scip.zip not found - run 'make generate-scip-testdata' to generate")
	}

	tmpDir := t.TempDir()
	createFiles(t, filePath, tmpDir)

	// If we have expected output, verify correctness
	expectedDir := "testdata/expected/lsif"
	if _, err := os.Stat(expectedDir); err == nil {
		filepath.WalkDir(expectedDir, func(path string, d os.DirEntry, err error) error {
			if err != nil || d.IsDir() {
				return err
			}

			relPath, err := filepath.Rel(expectedDir, path)
			if err != nil {
				return err
			}

			verifyCorrectnessOf(t, tmpDir, filepath.Join("lsif", relPath))
			return nil
		})
	}
}

func verifyCorrectnessOf(t *testing.T, tmpDir, fileName string) {
	t.Helper()

	file, err := os.ReadFile(filepath.Join(tmpDir, fileName))
	require.NoError(t, err, "failed to read output file: %s", fileName)

	var buf bytes.Buffer
	require.NoError(t, json.Indent(&buf, file, "", "    "))

	expectedPath := filepath.Join("testdata/expected/", fileName)
	expected, err := os.ReadFile(expectedPath)
	if os.IsNotExist(err) {
		t.Logf("Expected file not found: %s - skipping comparison", expectedPath)
		return
	}
	require.NoError(t, err)

	require.Equal(t, string(expected), buf.String(), "output mismatch for %s", fileName)
}

func verifyJSONStructure(t *testing.T, filePath string) {
	t.Helper()

	data, err := os.ReadFile(filePath)
	require.NoError(t, err)

	var ranges []SerializedRange
	require.NoError(t, json.Unmarshal(data, &ranges))

	// Verify each range has required fields
	for i, r := range ranges {
		require.GreaterOrEqual(t, r.StartLine, int32(0), "range %d has invalid start_line", i)
		require.GreaterOrEqual(t, r.StartChar, int32(0), "range %d has invalid start_char", i)
		// definition_path, hover, and references are optional
	}
}

func createFiles(t *testing.T, filePath, tmpDir string) {
	t.Helper()

	file, err := os.Open(filePath)
	require.NoError(t, err)
	defer file.Close()

	parser, err := NewParser(context.Background(), file)
	require.NoError(t, err)

	zipFileName := filepath.Join(tmpDir, "output.zip")
	w, err := os.Create(zipFileName)
	require.NoError(t, err)
	defer os.Remove(zipFileName)

	_, err = io.Copy(w, parser)
	require.NoError(t, err)
	require.NoError(t, w.Close())
	require.NoError(t, parser.Close())

	extractZipFiles(t, tmpDir, zipFileName)
}

func extractZipFiles(t *testing.T, tmpDir, zipFileName string) {
	t.Helper()

	zipReader, err := zip.OpenReader(zipFileName)
	require.NoError(t, err)
	defer zipReader.Close()

	for _, file := range zipReader.File {
		zippedFile, err := file.Open()
		require.NoError(t, err)

		fileDir, fileName := filepath.Split(file.Name)
		require.NoError(t, os.MkdirAll(filepath.Join(tmpDir, fileDir), os.ModePerm))

		outputFile, err := os.Create(filepath.Join(tmpDir, fileDir, fileName))
		require.NoError(t, err)

		_, err = io.Copy(outputFile, zippedFile)
		require.NoError(t, err)

		zippedFile.Close()
		outputFile.Close()
	}
}
