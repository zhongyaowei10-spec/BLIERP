#!/bin/bash
set -eu
exec 3<>/dev/tcp/127.0.0.1/9999
printf 'GET /jshERP-boot/platformConfig/getPlatform/name HTTP/1.0\r\nHost: localhost\r\nConnection: close\r\n\r\n' >&3
read -r proto status rest <&3
test "$status" = 200
