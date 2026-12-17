#!/bin/bash

set -e

CONFIG_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$CONFIG_DIR/zsg"

./ZigSeedGlitchless
