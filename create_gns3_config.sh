CONFIG_FILE="$HOME/.config/GNS3/2.2/gns3_server.conf"

cat > "$CONFIG_FILE" <<'EOF'
[Server]
host = localhost
port = 3080
ssl = False
user =
password =

[Qemu]
enable_kvm = false
EOF

echo "GNS3 configuration created at: $CONFIG_FILE"