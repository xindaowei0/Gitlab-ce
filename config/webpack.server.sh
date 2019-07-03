#!/usr/bin/env bash

export NODE_ENV=development
export NODE_OPTIONS="--max-old-space-size=3584"

echo "DEV_SERVER_PORT: $DEV_SERVER_PORT"
echo "LIVE_RELOAD: $LIVE_RELOAD"
if [ "$LIVE_RELOAD" == "true" ]; then
    webpack-dev-server --config config/webpack.config.js
else 
    yarn run webpack
    echo "Starting webserver on $DEV_SERVER_PORT"
    ruby -run -e httpd public/assets/webpack/ -p $DEV_SERVER_PORT
fi