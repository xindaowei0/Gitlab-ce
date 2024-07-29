#!/usr/bin/env bash

## Check if there are uncommitted changes

if git diff --exit-code; then
  echo "Clean repo"
else
  echo "There are uncommitted changes. Please commit them and then run this command"
  exit 1
fi

## Run this at the root of the GitLab Rails app

repo=https://gitlab.com/gitlab-org/cells/topology-service.git
ref=${REF:-main}
tmp=$(mktemp -d)

git clone --single-branch --branch "$ref" $repo --depth 1 "${tmp}"
echo "Checked out ${ref}"

gem_source=$tmp/clients/ruby
gem_target="vendor/gems/gitlab-topology-service-client"

cp $gem_source/Gemfile $gem_source/Gemfile.lock $gem_source/*.gemspec $gem_target/
cp -r $tmp/clients/ruby/lib/ $gem_target/lib/

## Fixing .gemspec file
ruby scripts/clean-topology-service-gemspec.rb $gem_target/gitlab-topology-service-client.gemspec

## Commit Changes
git add $gem_target
if git diff --exit-code master $gem_target; then
  echo "No changes to commit"
else
  echo "Committing code"
  git commit -m 'Updating Topology Service Client Gem' -m 'changelog: other'
fi
