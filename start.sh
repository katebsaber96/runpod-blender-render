#!/bin/bash
set -e

mkdir -p /root/.ssh /workspace/logs
chmod 700 /root/.ssh
if [ -n "$PUBLIC_KEY" ]; then
    echo "$PUBLIC_KEY" >> /root/.ssh/authorized_keys
    chmod 600 /root/.ssh/authorized_keys
fi
ssh-keygen -A > /dev/null
/usr/sbin/sshd

# Anything written to /workspace/logs/pod.log shows up in RunPod's container logs.
echo "$(date -u +%H:%M:%S) pod ready: $(blender --version | head -1), $(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null || echo 'no GPU')" >> /workspace/logs/pod.log
exec tail -n +1 -F /workspace/logs/pod.log
