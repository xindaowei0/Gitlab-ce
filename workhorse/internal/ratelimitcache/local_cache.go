package ratelimitcache

import (
	"sync"
	"time"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"
)

const localCacheMaxSize = 10000

// localCache provides an in-memory cache for user blocks.
type localCache struct {
	mu     sync.RWMutex
	blocks map[string]time.Time
}

// newLocalCache creates a new localCache.
func newLocalCache() *localCache {
	return &localCache{
		blocks: make(map[string]time.Time),
	}
}

// isBlocked checks if a user is blocked in the local cache.
// Returns (blockedUntil, true) if blocked and not expired.
// Returns (time.Time{}, false) if not blocked or expired.
func (c *localCache) isBlocked(userKey string) (time.Time, bool) {
	c.mu.RLock()
	blockedUntil, exists := c.blocks[userKey]
	c.mu.RUnlock()

	if !exists {
		return time.Time{}, false
	}

	if time.Now().After(blockedUntil) {
		c.remove(userKey)
		return time.Time{}, false
	}

	return blockedUntil, true
}

// setBlock records that a user is blocked until the specified time.
func (c *localCache) setBlock(userKey string, blockedUntil time.Time) {
	c.mu.Lock()
	if len(c.blocks) >= localCacheMaxSize {
		c.blocks = make(map[string]time.Time)
		log.Info("blockcache: cleared local cache as it has reached capacity")
	}
	c.blocks[userKey] = blockedUntil
	c.mu.Unlock()
}

// remove deletes a user from the local cache.
func (c *localCache) remove(userKey string) {
	c.mu.Lock()
	delete(c.blocks, userKey)
	c.mu.Unlock()
}
