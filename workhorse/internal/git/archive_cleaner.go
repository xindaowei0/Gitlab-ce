package git

import (
	"io/fs"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"
)

const (
	lastModifiedTimeMins = 120

	// For `/path/project-N/sha/@v2/archive.zip`, `find /path -maxdepth 4` will find this file
	maxArchiveDepth = 4
)

// archiveCleaner removes cached repository archives
// that are generated on-the-fly by Gitaly. These files are stored in the
// following form (as defined in lib/gitlab/git/repository.rb) and served
// by GitLab Workhorse:
//
// /path/to/repository/downloads/project-N/sha/@v2/archive.format
//
// Legacy paths omit the @v2 prefix.
//
// For example:
//
// /var/opt/gitlab/gitlab-rails/shared/cache/archive/project-1/master/@v2/archive.zip
type archiveCleaner struct {
	path    string
	enabled bool
	mutex   sync.Mutex
}

func newArchiveCleaner() *archiveCleaner {
	return &archiveCleaner{}
}

// RegisterPath registers the root storage path for the archive cache.
func (s *archiveCleaner) RegisterPath(path string) {
	s.mutex.Lock()
	defer s.mutex.Unlock()

	if s.path != "" {
		if s.path != path {
			log.WithFields(log.Fields{"old_path": s.path, "new_path": path}).Error("archiveCleaner already set")
		} else {
			log.WithFields(log.Fields{"storage_path": path}).Info("archiveCleaner path registered")
		}
	}

	s.path = path

	if !s.enabled && s.isValidPath() {
		log.Info("ArchivePath starting...")
		s.enabled = true
		s.start()
	}
}

func (s *archiveCleaner) isValidPath() bool {
	return s.path != "" && s.path != "/"
}

func (s *archiveCleaner) start() {
	// Run Goroutine to clean up old archives
	go func() {
		ticker := time.NewTicker(time.Hour)
		defer ticker.Stop()

		// Run once immediately
		s.execute()

		// Then run periodically
		for range ticker.C {
			s.execute()
		}
	}()
}

func (s *archiveCleaner) execute() {
	if !isDirectory(s.path) {
		return
	}

	s.cleanUpOldArchives()
	s.cleanUpEmptyDirectories()
}

// cleanUpOldArchives removes archive files older than the specified time.
func (s *archiveCleaner) cleanUpOldArchives() {
	cutoffTime := time.Now().Add(-time.Duration(lastModifiedTimeMins) * time.Minute)

	err := filepath.WalkDir(s.path, func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return nil
		}

		return s.cleanEntry(path, d, cutoffTime)
	})

	if err != nil {
		log.WithError(err).Error("error walking archiveCleaner path")
	}
}

func (s *archiveCleaner) cleanEntry(path string, d fs.DirEntry, cutoffTime time.Time) error {
	if d.IsDir() {
		// Skip directories beyond our max depth
		relPath, err := filepath.Rel(s.path, path)
		if err != nil {
			return nil
		}

		// Count depth (empty string splits to 1 for root path)
		depth := len(strings.Split(relPath, string(os.PathSeparator)))
		if depth > maxArchiveDepth {
			return fs.SkipDir
		}

		return nil
	}

	// Process only archive files
	if isArchiveFile(path) {
		info, err := d.Info()
		if err != nil {
			return nil
		}

		// Delete if older than cutoff
		if info.ModTime().Before(cutoffTime) {
			log.WithFields(log.Fields{"path": path, "modified_time": info.ModTime()}).Info("Removing old archive")
			err := os.Remove(path)

			if err != nil {
				log.WithFields(log.Fields{"path": path, "error": err}).Error("failed to remove old archive")
			}
		}
	}

	return nil
}

// cleanUpEmptyDirectories removes empty directories starting from the deepest level.
func (s *archiveCleaner) cleanUpEmptyDirectories() {
	// We'll need to make multiple passes to handle nested empty directories
	for depth := maxArchiveDepth - 1; depth >= 1; depth-- {
		s.cleanUpEmptyDirectoriesWithDepth(depth)
	}
}

// cleanUpEmptyDirectoriesWithDepth removes empty directories at a specific depth.
func (s *archiveCleaner) cleanUpEmptyDirectoriesWithDepth(targetDepth int) {
	var dirsToCheck []string

	// First collect directories at the right depth
	err := filepath.WalkDir(s.path, func(path string, d fs.DirEntry, err error) error {
		if err != nil || !d.IsDir() {
			return nil
		}

		relPath, err := filepath.Rel(s.path, path)
		if err != nil {
			return nil
		}

		// Skip root directory
		if relPath == "." {
			return nil
		}

		// Count depth
		depth := len(strings.Split(relPath, string(os.PathSeparator)))
		if depth == targetDepth {
			dirsToCheck = append(dirsToCheck, path)
			return fs.SkipDir // Skip deeper directories
		} else if depth > targetDepth {
			return fs.SkipDir
		}

		return nil
	})

	if err != nil {
		log.WithError(err).Error("error walking archiveCleaner path for empty directories")
	}

	// Now check each directory and delete if empty
	for _, dir := range dirsToCheck {
		isEmpty, err := isDirEmpty(dir)
		if err == nil && isEmpty {
			log.WithFields(log.Fields{"path": dir}).Info("Removing empty directory")
			removeErr := os.Remove(dir)

			if removeErr != nil {
				log.WithFields(log.Fields{"path": dir}).WithError(err).Error("error removing directory")
			}
		}
	}
}

// isArchiveFile checks if a file has an archive extension.
func isArchiveFile(path string) bool {
	ext := strings.ToLower(filepath.Ext(path))
	switch ext {
	case ".tar", ".bz2", ".gz", ".zip":
		return true
	default:
		// Also check for .tar.gz
		if strings.HasSuffix(path, ".tar.gz") {
			return true
		}
		return false
	}
}

// isDirEmpty checks if a directory is empty.
func isDirEmpty(dir string) (bool, error) {
	f, err := os.Open(filepath.Clean(dir))
	if err != nil {
		return false, err
	}
	defer func() { _ = f.Close() }()

	_, err = f.Readdirnames(1)
	if err == nil {
		// Directory is not empty
		return false, nil
	}

	// Directory is empty if we got EOF
	return true, nil
}

func isDirectory(path string) bool {
	info, err := os.Stat(path)
	if err != nil {
		return false
	}
	return info.IsDir()
}
