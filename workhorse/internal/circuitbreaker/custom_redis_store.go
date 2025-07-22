/*
* This is a custom implementation of gobreaker.RedisStore. This implementation accepts a Redis client instead of an address,
* and sets the expiry of keys in the store to keyExpiry instead of having no expiry.
* It also uses a sync.Map to manage the map of mutexes for safer concurrency.
 */

package circuitbreaker

import (
	"context"
	"errors"
	"fmt"
	"sync"
	"sync/atomic"
	"time"

	"github.com/go-redsync/redsync/v4"
	"github.com/go-redsync/redsync/v4/redis/goredis/v9"
	"github.com/redis/go-redis/v9"
	"gitlab.com/gitlab-org/gitlab/workhorse/internal/log"
)

const (
	mutexTimeout = 5 * time.Second
	keyExpiry    = 30 * time.Minute
	capacity     = 10_000
)

// RedisStore is a custom implementation of gobreaker.RedisStore.
type RedisStore struct {
	ctx       context.Context
	client    *redis.Client
	rs        *redsync.Redsync
	mutex     sync.Map
	mutexSize uint32
}

// NewRedisStore creates a RedisStore given a redis client. This implementation deviates from the gobreaker.RedisStore implementation
// by accepting a client instead of an address.
func NewRedisStore(client *redis.Client) *RedisStore {
	return &RedisStore{
		ctx:       context.TODO(), // lint:allow context.TODO
		client:    client,
		rs:        redsync.New(goredis.NewPool(client)),
		mutex:     sync.Map{},
		mutexSize: 0,
	}
}

// Lock acquires a distributed lock using the provided name.
func (store *RedisStore) Lock(name string) error {
	if value, ok := store.mutex.Load(name); ok {
		mutex := value.(*redsync.Mutex)
		return mutex.Lock()
	}

	mutex := store.rs.NewMutex(name, redsync.WithExpiry(mutexTimeout))
	store.mutex.Store(name, mutex)
	atomic.AddUint32(&store.mutexSize, 1)
	return mutex.Lock()
}

// Unlock releases the distributed lock using the provided name. This adds additional error handling to the gobreaker.RedisStore
// implementation.
func (store *RedisStore) Unlock(name string) error {
	if value, ok := store.mutex.Load(name); ok {
		mutex := value.(*redsync.Mutex)
		var err error
		ok, err := mutex.Unlock()
		if ok && err == nil {
			return nil
		}
		if err != nil {
			return fmt.Errorf("unlock failed: %w", err)
		}
	} else {
		return errors.New("unlock failed: mutex not found")
	}

	return errors.New("unlock unsuccessful")
}

// GetData retrieves data for the given key.
func (store *RedisStore) GetData(name string) ([]byte, error) {
	return store.client.Get(store.ctx, name).Bytes()
}

// SetData stores the provided data for the given key. This implementation deviates from the gobreaker.RedisStore implementation
// by setting an expiry for the key.
func (store *RedisStore) SetData(name string, data []byte) error {
	return store.client.Set(store.ctx, name, data, keyExpiry).Err()
}

func (store *RedisStore) isUserTracked(userKey string) bool {
	_, err := store.GetData(sharedStateKey(userKey))
	if err != nil {
		if errors.Is(err, redis.Nil) {
			return false
		}

		log.WithError(err).Info("gobreaker: failed to get data from Redis store")
		return false
	}

	return true
}

func (store *RedisStore) canAcceptUser(userKey string) bool {
	currentSize := atomic.LoadUint32(&store.mutexSize)
	if currentSize < capacity {
		return true
	} else {
		_, ok := store.mutex.Load(mutexKey(userKey))
		return ok
	}
}

func sharedStateKey(userKey string) string {
	return "gobreaker:state:" + userKey
}

func mutexKey(name string) string {
	return "gobreaker:mutex:" + name
}
