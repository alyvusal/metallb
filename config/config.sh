#!/bin/bash
BASE_PATH=$(dirname $0)

kubectl apply -f $PWD/$BASE_PATH/l2-ipaddress.yml
sudo route add -net 192.168.55.0/24 gw 172.18.0.1
