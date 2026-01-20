package gitaly

import (
	"testing"

	"github.com/sirupsen/logrus"
	"github.com/stretchr/testify/require"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/config"
)

func TestInitialize(t *testing.T) {
	logger := logrus.New()

	t.Run("with default config", func(t *testing.T) {
		cfg := config.ClientRetryConfig{
			MaxAttempts: 4,
			MaxBackoff:  1.4,
		}
		Initialize(&cfg, logger)

		require.NotNil(t, retryConfig)
		require.InDelta(t, 4, retryConfig.MaxAttempts, 0.0001)
		require.InDelta(t, 1.4, retryConfig.MaxBackoff, 0.0001)
		require.NotNil(t, sidechannelRegistry)
		require.NotEmpty(t, serviceConfig)
	})

	t.Run("with custom config", func(t *testing.T) {
		cfg := config.ClientRetryConfig{
			MaxAttempts: 5,
			MaxBackoff:  2.0,
		}
		Initialize(&cfg, logger)

		require.NotNil(t, retryConfig)
		require.InDelta(t, 5, retryConfig.MaxAttempts, 0.0001)
		require.InDelta(t, 2.0, retryConfig.MaxBackoff, 0.0001)
		require.NotEmpty(t, serviceConfig)
	})
}

func TestNewConnectionUsesConfig(t *testing.T) {
	logger := logrus.New()

	t.Run("uses default config when retryConfig is nil", func(t *testing.T) {
		retryConfig = nil
		cfg := config.ClientRetryConfig{
			MaxAttempts: 4,
			MaxBackoff:  1.4,
		}
		Initialize(&cfg, logger)

		require.NotNil(t, retryConfig)
		require.NotEmpty(t, serviceConfig)
	})

	t.Run("uses custom config when provided", func(t *testing.T) {
		customCfg := config.ClientRetryConfig{
			MaxAttempts: 10,
			MaxBackoff:  5.0,
		}
		Initialize(&customCfg, logger)

		require.InDelta(t, 10, retryConfig.MaxAttempts, 0.0001)
		require.InDelta(t, 5.0, retryConfig.MaxBackoff, 0.0001)
		require.NotEmpty(t, serviceConfig)
	})
}
