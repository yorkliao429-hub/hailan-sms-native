#!/bin/zsh
set -e
cd "$(dirname "$0")"
if [ ! -d node_modules ]; then
  echo "Installing Capacitor dependencies..."
  npm install
fi
if [ ! -d ios ]; then
  echo "Creating iOS project..."
  npx cap add ios
fi
npx cap sync ios
npx cap open ios
