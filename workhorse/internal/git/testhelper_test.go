package git

import (
	"os"
	"testing"

	"github.com/sirupsen/logrus"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/gitaly"
)

func TestMain(m *testing.M) {
	gitaly.Initialize(nil, logrus.StandardLogger())
	os.Exit(m.Run())
}
