#!/bin/sh
# Redraws docs/portfolio/shots/*.png from the app's own views, using invented sessions and a throwaway home folder.
set -eu
cd "$(dirname "$0")/../.."
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
swiftc -D TESTING mod/bin/VoiceCore.swift mod/bin/Threads.swift mod/bin/bar.swift docs/portfolio/shots.swift -o "$T/shots"
mkdir -p "$T/home" docs/portfolio/shots
CFFIXED_USER_HOME="$T/home" SHOTS_OUT="$PWD/docs/portfolio/shots" "$T/shots"
