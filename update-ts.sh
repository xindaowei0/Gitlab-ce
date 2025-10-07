#!/bin/bash

set -x

rm -rf vendor/gems/gitlab-topology-service-client/.
cp -r ../topology-service/clients/ruby/* vendor/gems/gitlab-topology-service-client/
rm -rf vendor/gems/gitlab-topology-service-client/{vendor,spec}
