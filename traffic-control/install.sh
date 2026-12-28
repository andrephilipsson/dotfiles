#!/bin/sh
set -eu

app="$HOME/Applications/Traffic Control.app"
label=$(plutil -extract CFBundleIdentifier raw traffic-control/Info.plist)
agent="$HOME/Library/LaunchAgents/$label.plist"
domain="gui/$(id -u)"

mkdir -p "$HOME/Applications" "$(dirname "$agent")"
tmp=$(mktemp -d "$HOME/Applications/.traffic-control.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
bundle="$tmp/Traffic Control.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
cp traffic-control/Info.plist "$bundle/Contents/"
cp traffic-control/TrafficControl.icns "$bundle/Contents/Resources/"
swiftc -O traffic-control/main.swift -o "$bundle/Contents/MacOS/TrafficControl"
codesign -s - --force "$bundle"

plutil -create xml1 "$tmp/agent.plist"
plutil -insert Label -string "$label" "$tmp/agent.plist"
plutil -insert Program -string "$app/Contents/MacOS/TrafficControl" "$tmp/agent.plist"
plutil -insert RunAtLoad -bool true "$tmp/agent.plist"

if [ -e "$app" ] && [ "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")" != "$label" ]; then
    echo "Refusing to replace unrelated $app" >&2
    exit 1
fi
if launchctl print "$domain/$label" >/dev/null 2>&1; then
    launchctl bootout "$domain/$label"
fi
if [ -e "$app" ]; then mv "$app" "$tmp/old.app"; fi
mv "$bundle" "$app"
mv "$tmp/agent.plist" "$agent"
launchctl bootstrap "$domain" "$agent"
