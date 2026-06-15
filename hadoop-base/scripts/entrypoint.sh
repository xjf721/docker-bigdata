#!/usr/bin/env bash
set -euo pipefail

export HADOOP_HEAPSIZE_MAX="${HADOOP_HEAPSIZE_MAX:-1024}"
export HDFS_NAMENODE_OPTS="${HDFS_NAMENODE_OPTS:--Xmx${NAMENODE_HEAP_MB:-1024}m}"
export HDFS_DATANODE_OPTS="${HDFS_DATANODE_OPTS:--Xmx${DATANODE_HEAP_MB:-768}m}"
export YARN_RESOURCEMANAGER_HEAPSIZE="${RESOURCEMANAGER_HEAP_MB:-1024}"
export YARN_NODEMANAGER_HEAPSIZE="${NODEMANAGER_HEAP_MB:-768}"
export HADOOP_JOB_HISTORYSERVER_HEAPSIZE="${HISTORYSERVER_HEAP_MB:-512}"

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
  namenode)
    if [[ ! -f /data/hdfs/namenode/current/VERSION ]]; then
      echo "Formatting NameNode for the first startup..."
      hdfs namenode -format -force -nonInteractive
    fi
    exec hdfs namenode
    ;;
  datanode)
    wait_for_port namenode 8020 "HDFS NameNode"
    exec hdfs datanode
    ;;
  resourcemanager)
    wait_for_hdfs
    exec yarn resourcemanager
    ;;
  nodemanager)
    wait_for_port resourcemanager 8032 "YARN ResourceManager"
    exec yarn nodemanager
    ;;
  proxyserver)
    wait_for_port resourcemanager 8032 "YARN ResourceManager"
    exec yarn proxyserver
    ;;
  historyserver)
    wait_for_hdfs
    hdfs dfs -mkdir -p /tmp/hadoop-yarn/staging/history/done_intermediate /tmp/hadoop-yarn/staging/history/done
    hdfs dfs -chmod -R 1777 /tmp/hadoop-yarn/staging/history
    exec mapred historyserver
    ;;
  shell)
    exec bash
    ;;
  help)
    echo "Usage: hadoop-entrypoint {namenode|datanode|resourcemanager|nodemanager|proxyserver|historyserver|shell}"
    ;;
  *)
    exec "$@"
    ;;
esac
