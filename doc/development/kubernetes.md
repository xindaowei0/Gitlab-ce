# Kubernetes Development Guide

## Development

### kubeclient

The `kubeclient` gem does not support different types from a single
client, we have created a wrapper class, `KubeClient` that will enable
you to achieve this

### Reactive caching

We use reactive caching to avoid calls to a Kubernetes resource during a
web request.

## Testing

We have some Webmock stubs in a helper called...

## Security

A key thing to remember is that the GitLab kubernetes integration can
connect to any server - it does not even have to a valid Kubernetes
server.

## Debugging

...
