/*
* This is a custom implementation of gobreaker.RedisStore. This implementation accepts a Redis client instead of an address.
* It also sets the expiry of keys in the store to 5 minutes, instead of having no expiry.
 */

package circuitbreaker

import (
	"context"
	"errors"
	"time"

	"github.com/go-redsync/redsync/v4"
	"github.com/go-redsync/redsync/v4/redis/goredis/v9"
	"github.com/redis/go-redis/v9"
)

const (
	mutexTimeout = 5 * time.Second
	keyExpiry    = 5 * time.Minute
)

type RedisStore struct {
	ctx    context.Context
	client *redis.Client
	rs     *redsync.Redsync
	mutex  map[string]*redsync.Mutex
}

func NewRedisStore(client *redis.Client) *RedisStore {
	return &RedisStore{
		ctx:    context.Background(),
		client: client,
		rs:     redsync.New(goredis.NewPool(client)),
		mutex:  map[string]*redsync.Mutex{},
	}
}

func (rs *RedisStore) Lock(name string) error {
	mutex, ok := rs.mutex[name]
	if ok {
		return mutex.Lock()
	}

	mutex = rs.rs.NewMutex(name, redsync.WithExpiry(mutexTimeout))
	rs.mutex[name] = mutex
	return mutex.Lock()
}

func (rs *RedisStore) Unlock(name string) error {
	mutex, ok := rs.mutex[name]
	if ok {
		var err error
		ok, err = mutex.Unlock()
		if ok && err == nil {
			return nil
		}
	}
	return errors.New("unlock failed")
}

func (rs *RedisStore) GetData(name string) ([]byte, error) {
	return rs.client.Get(rs.ctx, name).Bytes()
}

func (rs *RedisStore) SetData(name string, data []byte) error {
	return rs.client.Set(rs.ctx, name, data, keyExpiry).Err()
}
