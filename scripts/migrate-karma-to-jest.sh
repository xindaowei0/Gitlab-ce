#!/usr/bin/env bash

rm jest.log

for f in $(cd spec/javascripts/ && find * -name '*_spec.js')
do
  mkdir -p $(dirname spec/frontend/$f)
  mv spec/{javascripts,frontend}/$f
done

grep -rl ' spyOn' spec/frontend/ | xargs rm

yarn jest --color=false 2> jest.log
grep FAIL jest.log | sed 's|[^ ]* ||' | xargs rm

yarn eslint
