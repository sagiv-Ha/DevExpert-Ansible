#!/bin/bash
set -e

mkdir -p /root/.ssh
chmod 700 /root/.ssh

if [ ! -f /root/.ssh/id_rsa ]; then
    ssh-keygen -t rsa -b 4096 -f /root/.ssh/id_rsa -N ""
fi

for host in node1 node2; do
    echo "Waiting for SSH on $host..."

    until sshpass -p ubuntu ssh \
        -o StrictHostKeyChecking=no \
        -o UserKnownHostsFile=/dev/null \
        ubuntu@$host "echo SSH is ready"; do
        sleep 2
    done

    sshpass -p ubuntu ssh-copy-id \
        -o StrictHostKeyChecking=no \
        -o UserKnownHostsFile=/dev/null \
        ubuntu@$host
done

tail -f /dev/null