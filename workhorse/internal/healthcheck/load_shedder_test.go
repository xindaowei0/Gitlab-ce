package healthcheck

import (
	"testing"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/sirupsen/logrus"
	"github.com/stretchr/testify/assert"
)

func TestLoadShedderThresholdExceeded(t *testing.T) {
	logger := logrus.New()
	reg := prometheus.NewRegistry()
	shedder := NewLoadShedder(100, 0, logger, reg)
	shedder.InitializeMetrics()

	// Initially should not shed
	assert.False(t, shedder.ShouldShedLoad())

	// Create a control response with backlog exceeding threshold
	controlResp := &PumaControlResponse{
		Workers:       2,
		BootedWorkers: 2,
		WorkerStatus: []PumaWorker{
			{
				Index:  0,
				Booted: true,
				LastStatus: PumaWorkerStatus{
					Backlog: 150,
				},
			},
			{
				Index:  1,
				Booted: true,
				LastStatus: PumaWorkerStatus{
					Backlog: 50,
				},
			},
		},
	}

	shedder.UpdateBacklog(controlResp)

	// Should shed load now (max backlog is 150, threshold is 100)
	assert.True(t, shedder.ShouldShedLoad())
	assert.Equal(t, 150, shedder.GetLastBacklog())
}

func TestLoadShedderThresholdNotExceeded(t *testing.T) {
	logger := logrus.New()
	reg := prometheus.NewRegistry()
	shedder := NewLoadShedder(100, 0, logger, reg)
	shedder.InitializeMetrics()

	controlResp := &PumaControlResponse{
		Workers:       2,
		BootedWorkers: 2,
		WorkerStatus: []PumaWorker{
			{
				Index:  0,
				Booted: true,
				LastStatus: PumaWorkerStatus{
					Backlog: 50,
				},
			},
			{
				Index:  1,
				Booted: true,
				LastStatus: PumaWorkerStatus{
					Backlog: 30,
				},
			},
		},
	}

	shedder.UpdateBacklog(controlResp)

	// Should not shed load (max backlog is 50, threshold is 100)
	assert.False(t, shedder.ShouldShedLoad())
	assert.Equal(t, 50, shedder.GetLastBacklog())
}

func TestLoadShedderTransition(t *testing.T) {
	logger := logrus.New()
	reg := prometheus.NewRegistry()
	shedder := NewLoadShedder(100, 0, logger, reg)
	shedder.InitializeMetrics()

	// Start below threshold
	controlResp := &PumaControlResponse{
		Workers:       1,
		BootedWorkers: 1,
		WorkerStatus: []PumaWorker{
			{
				Index:  0,
				Booted: true,
				LastStatus: PumaWorkerStatus{
					Backlog: 50,
				},
			},
		},
	}

	shedder.UpdateBacklog(controlResp)
	assert.False(t, shedder.ShouldShedLoad())

	// Exceed threshold
	controlResp.WorkerStatus[0].LastStatus.Backlog = 150
	shedder.UpdateBacklog(controlResp)
	assert.True(t, shedder.ShouldShedLoad())

	// Drop back below threshold
	controlResp.WorkerStatus[0].LastStatus.Backlog = 50
	shedder.UpdateBacklog(controlResp)
	assert.False(t, shedder.ShouldShedLoad())
}

func TestLoadShedderNilResponse(t *testing.T) {
	logger := logrus.New()
	reg := prometheus.NewRegistry()
	shedder := NewLoadShedder(100, 0, logger, reg)
	shedder.InitializeMetrics()

	// Should handle nil response gracefully
	shedder.UpdateBacklog(nil)
	assert.False(t, shedder.ShouldShedLoad())
}

func TestLoadShedderEmptyWorkers(t *testing.T) {
	logger := logrus.New()
	reg := prometheus.NewRegistry()
	shedder := NewLoadShedder(100, 0, logger, reg)
	shedder.InitializeMetrics()

	controlResp := &PumaControlResponse{
		Workers:       0,
		BootedWorkers: 0,
		WorkerStatus:  []PumaWorker{},
	}

	shedder.UpdateBacklog(controlResp)
	assert.False(t, shedder.ShouldShedLoad())
}

func TestLoadShedderGetThreshold(t *testing.T) {
	logger := logrus.New()
	reg := prometheus.NewRegistry()
	shedder := NewLoadShedder(250, 0, logger, reg)
	shedder.InitializeMetrics()

	assert.Equal(t, 250, shedder.GetThreshold())
}
