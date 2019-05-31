#!/bin/sh

new_karma_specs_count=`git diff --name-only master | grep spec/javascripts | wc -l`

if [ $new_karma_specs_count -gt 0 ]; then
  echo "Please use Jest testing suite (spec/frontend) instead of Karma-Jasmine (spec/javascripts)."
  exit 1
else
  echo "No new Karma specs found. Thank you!"
  exit 0
fi
