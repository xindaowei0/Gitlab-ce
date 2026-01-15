package healthcheck

import (
	"sync"
	"sync/atomic"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"
	"github.com/sirupsen/logrus"
)

// LoadShedder determines whether to shed load based on Puma backlog metrics
type LoadShedder struct {
	logger              *logrus.Logger
	backlogThreshold    int32
	retryAfterSeconds   int32
	lastBacklogSnapshot atomic.Int32
	mu                  sync.RWMutex
	shouldShed          bool

	// Prometheus metrics
	backlogGauge     prometheus.Gauge
	thresholdGauge   prometheus.Gauge
	shedLoadGauge    prometheus.Gauge
	shedLoadCounter  prometheus.Counter
	allowLoadCounter prometheus.Counter
}

// NewLoadShedder creates a new load shedder with the specified backlog threshold
func NewLoadShedder(backlogThreshold int, retryAfterSeconds int, logger *logrus.Logger, reg prometheus.Registerer) *LoadShedder {
	promFactory := promauto.With(reg)

	return &LoadShedder{
		logger:            logger,
		backlogThreshold:  int32(backlogThreshold),  // #nosec G115
		retryAfterSeconds: int32(retryAfterSeconds), // #nosec G115
		shouldShed:        false,
		backlogGauge: promFactory.NewGauge(prometheus.GaugeOpts{
			Name: "workhorse_puma_backlog",
			Help: "Current maximum backlog across all Puma workers",
		}),
		thresholdGauge: promFactory.NewGauge(prometheus.GaugeOpts{
			Name: "workhorse_load_shedding_threshold",
			Help: "Configured backlog threshold for load shedding",
		}),
		shedLoadGauge: promFactory.NewGauge(prometheus.GaugeOpts{
			Name: "workhorse_load_shedding_active",
			Help: "Whether load shedding is currently active (1 = shedding, 0 = not shedding)",
		}),
		shedLoadCounter: promFactory.NewCounter(prometheus.CounterOpts{
			Name: "workhorse_load_shedding_total",
			Help: "Total number of times load shedding was activated",
		}),
		allowLoadCounter: promFactory.NewCounter(prometheus.CounterOpts{
			Name: "workhorse_load_shedding_disabled_total",
			Help: "Total number of times load shedding was deactivated",
		}),
	}
}

// UpdateBacklog updates the current backlog metric from Puma control server data
// It takes the maximum backlog across all workers
func (ls *LoadShedder) UpdateBacklog(controlResp *PumaControlResponse) {
	if controlResp == nil || len(controlResp.WorkerStatus) == 0 {
		return
	}

	maxBacklog := int32(0)
	for _, worker := range controlResp.WorkerStatus {
		if worker.LastStatus.Backlog > int(maxBacklog) {
			maxBacklog = int32(worker.LastStatus.Backlog) // #nosec G115
		}
	}

	ls.lastBacklogSnapshot.Store(maxBacklog)

	// Update backlog gauge
	ls.backlogGauge.Set(float64(maxBacklog))

	// Determine if we should shed load
	ls.mu.Lock()
	defer ls.mu.Unlock()

	shouldShed := maxBacklog >= ls.backlogThreshold
	if shouldShed != ls.shouldShed {
		ls.shouldShed = shouldShed
		if shouldShed {
			ls.logger.WithFields(map[string]interface{}{
				"max_backlog":       maxBacklog,
				"backlog_threshold": ls.backlogThreshold,
			}).Warn("Load shedding enabled: backlog threshold exceeded")
			ls.shedLoadGauge.Set(1)
			ls.shedLoadCounter.Inc()
		} else {
			ls.logger.WithFields(map[string]interface{}{
				"max_backlog":       maxBacklog,
				"backlog_threshold": ls.backlogThreshold,
			}).Info("Load shedding disabled: backlog below threshold")
			ls.shedLoadGauge.Set(0)
			ls.allowLoadCounter.Inc()
		}
	}
}

// ShouldShedLoad returns whether load should be shed
func (ls *LoadShedder) ShouldShedLoad() bool {
	ls.mu.RLock()
	defer ls.mu.RUnlock()
	return ls.shouldShed
}

// GetLastBacklog returns the last recorded maximum backlog value
func (ls *LoadShedder) GetLastBacklog() int {
	return int(ls.lastBacklogSnapshot.Load())
}

// GetThreshold returns the configured backlog threshold
func (ls *LoadShedder) GetThreshold() int {
	return int(ls.backlogThreshold)
}

// GetRetryAfterSeconds returns the configured Retry-After header value in seconds
func (ls *LoadShedder) GetRetryAfterSeconds() int {
	return int(ls.retryAfterSeconds)
}

// InitializeMetrics sets the threshold gauge (should be called once after creation)
func (ls *LoadShedder) InitializeMetrics() {
	ls.thresholdGauge.Set(float64(ls.backlogThreshold))
	ls.shedLoadGauge.Set(0)
}
