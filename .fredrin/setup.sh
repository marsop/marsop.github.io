#!/usr/bin/env bash
# Worker setup for the Jekyll site: Ruby + ImageMagick headers (RMagick) + gems into vendor/bundle.
set -euo pipefail
cd "$(dirname "$0")/.."

# Prefer a user-local Ruby if one was installed to ~/.local/ruby.
if [ -x "$HOME/.local/ruby/bin/ruby" ]; then
  export PATH="$HOME/.local/ruby/bin:$PATH"
fi

SUDO=""
if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then SUDO="sudo"; fi

need_apt=0
command -v ruby >/dev/null 2>&1 || need_apt=1
[ -d /usr/include/ImageMagick-6 ] || [ -d /usr/include/ImageMagick-7 ] || need_apt=1
if [ "$need_apt" = 1 ] && command -v apt-get >/dev/null 2>&1 && { [ "$(id -u)" -eq 0 ] || [ -n "$SUDO" ]; }; then
  $SUDO apt-get update
  $SUDO apt-get install -y ruby-full build-essential zlib1g-dev libmagickwand-dev
fi

command -v ruby >/dev/null 2>&1 || { echo "setup: ruby not found (need Ruby 3.x; install it or run as root)" >&2; exit 1; }
if ! command -v bundle >/dev/null 2>&1; then gem install --no-document bundler; fi

bundle config set --local path 'vendor/bundle'
bundle install --jobs 4
echo "setup: done. Build: bundle exec jekyll build | Test: bundle exec rake test"
