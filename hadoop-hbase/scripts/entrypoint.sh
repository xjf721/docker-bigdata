#!/usr/bin/env bash
set -euo pipefail

export HBASE_HEAPSIZE="${HBASE_HEAP_MB:-1024}"
export HBASE_MASTER_OPTS="${HBASE_MASTER_OPTS:--Xms${HBASE_MASTER_HEAP_MB:-1024}m -Xmx${HBASE_MASTER_HEAP_MB:-1024}m}"
export HBASE_REGIONSERVER_OPTS="${HBASE_REGIONSERVER_OPTS:--Xms${HBASE_REGIONSERVER_HEAP_MB:-1024}m -Xmx${HBASE_REGIONSERVER_HEAP_MB:-1024}m}"
export HBASE_MANAGES_ZK=false

wait_for_port() {
  local host="$1"
  local port="$2"
  local label="${3:-$host:$port}"
  echo "Waiting for ${label}..."
  until nc -z "$host" "$port"; do
    sleep 2
  done
}

wait_for_hdfs() {
  wait_for_port namenode 8020 "HDFS NameNode"
  until hdfs dfsadmin -safemode get 2>/dev/null | grep -q 'Safe mode is OFF'; do
    echo "Waiting for HDFS safe mode to end..."
    sleep 3
  done
}

role="${1:-help}"

case "$role" in
  master)
    wait_for_hdfs
    wait_for_port zookeeper 2181 "ZooKeeper"
    exec hbase master start
    ;;
  regionserver)
    wait_for_hdfs
    wait_for_port zookeeper 2181 "ZooKeeper"
    wait_for_port hbase-master 16000 "HBase Master"
    exec hbase regionserver start
    ;;
  shell)
    exec hbase shell
    ;;
  bash)
    exec bash
    ;;
  help)
    echo "Usage: hbase-entrypoint {master|regionserver|shell|bash}"
    ;;
  *)
    exec "$@"
    ;;
esac
