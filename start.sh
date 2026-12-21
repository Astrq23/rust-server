#!/bin/bash
# Entrypoint cho Docker (Koyeb...). Binary đã được tải sẵn vào /usr/local/bin/pumpkin.
set -e

cd /server

# Khởi động Pumpkin server
exec pumpkin
