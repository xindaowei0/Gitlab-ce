#!/usr/bin/env bash

if ! yarn check --integrity > /dev/null 2> /dev/null
then
  echo
  echo "    $(tput setaf 1)yarn check --integrity$(tput sgr0) failed!"
  echo '    You are probably missing some dependencies.'
  echo "    Please run $(tput setaf 2)yarn install$(tput sgr0) and try again."
  echo
  exit 1
fi
