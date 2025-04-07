package context

import (
	"context"
	"net/http"
)

type ctxKey string

const (
	ExternalDependency    string = "external_dependency"
	ExternalDependencyKey ctxKey = "external_dependency_key"
	ObjectStorage         string = "object_storage"
	ObjectStorageKey      ctxKey = "object_storage_key"
)

func InjectKey(next http.Handler, key ctxKey, value string) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// SendURL is always used to make external calls, set to true
		ctx := context.WithValue(r.Context(), key, value)
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

func ExtractKey(ctxKey ctxKey) func(context.Context) string {
	return func(ctx context.Context) string {
		if c, ok := ctx.Value(ctxKey).(string); ok {
			return c
		}

		return "unknown"
	}
}
