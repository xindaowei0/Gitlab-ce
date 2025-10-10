package healthcheck

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/sirupsen/logrus"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/config"
)

// TestIntegrationSuccessTrackingOptimization demonstrates the complete integration
// of success tracking with readiness checks
func TestIntegrationSuccessTrackingOptimization(t *testing.T) {
	logger := logrus.New()
	logger.SetLevel(logrus.DebugLevel)

	// Create mock servers for readiness and control endpoints
	readinessCallCount := 0
	readinessServer := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		readinessCallCount++
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusOK)
		w.Write([]byte(`{"status": "ok"}`))
	}))
	defer readinessServer.Close()

	controlCallCount := 0
	controlServer := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		controlCallCount++
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusOK)
		w.Write([]byte(`{
			"workers": 2,
			"booted_workers": 2,
			"worker_status": [
				{"booted": true, "index": 0},
				{"booted": true, "index": 1}
			]
		}`))
	}))
	defer controlServer.Close()

	// Create health check server with success tracking
	cfg := config.HealthCheckConfig{
		ReadinessProbeURL: readinessServer.URL,
		PumaControlURL:    controlServer.URL,
		Timeout:           config.TomlDuration{Duration: 5 * time.Second},
		CheckInterval:     config.TomlDuration{Duration: 100 * time.Millisecond},
	}

	server := NewServer(cfg, logger, nil)

	// Create a checker with a short skip interval for testing using functional options
	skipInterval := 200 * time.Millisecond
	checker := NewPumaReadinessChecker(
		readinessServer.URL,
		controlServer.URL,
		5*time.Second,
		logger,
		WithSuccessChecker(server.GetOptimizedReadinessChecker()),
		WithSkipInterval(skipInterval),
	)
	server.AddReadinessChecker(checker)

	ctx := context.Background()

	// Test 1: Initial check should call endpoints
	initialReadinessCalls := readinessCallCount
	initialControlCalls := controlCallCount

	result := checker.Check(ctx)
	if !result.Healthy {
		t.Error("Expected healthy result for initial check")
	}
	if result.Details["skipped_due_to_recent_success"] == true {
		t.Error("Should not skip initial check")
	}
	if readinessCallCount <= initialReadinessCalls {
		t.Error("Should have made readiness endpoint call")
	}
	if controlCallCount <= initialControlCalls {
		t.Error("Should have made control endpoint call")
	}

	// Test 2: Record successful request and verify checks are skipped
	server.GetOptimizedReadinessChecker().RecordSuccess()

	readinessCallsBeforeSkip := readinessCallCount
	controlCallsBeforeSkip := controlCallCount

	result = checker.Check(ctx)
	if !result.Healthy {
		t.Error("Expected healthy result when skipping")
	}
	if result.Details["skipped_due_to_recent_success"] != true {
		t.Error("Should skip check due to recent success")
	}
	if readinessCallCount != readinessCallsBeforeSkip {
		t.Error("Should not have made additional readiness calls when skipping")
	}
	if controlCallCount <= controlCallsBeforeSkip {
		t.Error("Should have made additional control endpoint call even when skipping readiness")
	}

	// Test 3: Wait for skip interval to expire and verify checks resume
	time.Sleep(skipInterval + 50*time.Millisecond)

	result = checker.Check(ctx)
	if !result.Healthy {
		t.Error("Expected healthy result after skip interval expires")
	}
	if result.Details["skipped_due_to_recent_success"] == true {
		t.Error("Should not skip check after interval expires")
	}
	if readinessCallCount <= readinessCallsBeforeSkip {
		t.Error("Should have made readiness call after interval expires")
	}
	if controlCallCount <= controlCallsBeforeSkip {
		t.Error("Should have made control call after interval expires")
	}

	t.Logf("Total readiness calls: %d, Total control calls: %d", readinessCallCount, controlCallCount)
}
