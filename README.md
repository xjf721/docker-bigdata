# Docker Big Data

用于课程实验的分层 Hadoop/HBase Docker 环境。

## 目录

- `hadoop-base/`：Java 11 + Hadoop 3.4.3 基础镜像，以及可独立运行的非 HA Hadoop 集群。
- `hadoop-hbase/`：继承 Hadoop 基础镜像并加入 HBase 2.5.14，以及完整 Hadoop/HBase 集群。

两个目录均使用 `docker-compose.yml`，并通过各自的 Compose project name 隔离网络和数据卷。两套集群默认使用相同宿主机端口，不建议同时启动。

## 环境要求

- Docker Desktop 或 Docker Engine
- Docker Compose V2
- Hadoop 集群建议至少为 Docker 分配 8 GB 内存
- Hadoop/HBase 集群建议至少为 Docker 分配 12 GB 内存

## Hadoop 基础集群

```bash
cd hadoop-base
cp .env.example .env
docker compose build
docker compose up -d
docker compose ps
```

验证节点：

```bash
docker compose exec namenode hdfs dfsadmin -report
docker compose exec resourcemanager yarn node -list
docker compose exec namenode hdfs dfs -mkdir -p /user/hadoop
```

Web UI：

| 服务 | 地址 |
|---|---|
| NameNode | http://localhost:9870 |
| ResourceManager | http://localhost:8088 |
| MapReduce HistoryServer | http://localhost:19888 |
| YARN ProxyServer | http://localhost:8089 |

停止集群但保留数据：

```bash
docker compose down
```

停止并删除 HDFS 数据：

```bash
docker compose down -v
```

## Hadoop/HBase 集群

先构建基础镜像，再构建扩展镜像：

```bash
cd hadoop-base
docker compose build

cd ../hadoop-hbase
cp .env.example .env
docker compose build
docker compose up -d
docker compose ps
```

Web UI：

| 服务 | 地址 |
|---|---|
| NameNode | http://localhost:9870 |
| ResourceManager | http://localhost:8088 |
| MapReduce HistoryServer | http://localhost:19888 |
| YARN ProxyServer | http://localhost:8089 |
| HBase Master | http://localhost:16010 |
| RegionServer 1 | http://localhost:16031 |
| RegionServer 2 | http://localhost:16032 |
| RegionServer 3 | http://localhost:16033 |

HBase Shell 验证：

```bash
docker compose exec hbase-master hbase shell
```

在 Shell 中执行：

```text
status 'detailed'
create 'course_test', 'info'
put 'course_test', 'row1', 'info:name', 'docker-bigdata'
get 'course_test', 'row1'
scan 'course_test'
```

重启集群后再次执行 `scan 'course_test'`，可验证 HDFS named volume 中的数据仍然存在。

## 宿主机 Java Client

容器内客户端使用 Docker DNS，不需要额外配置。Windows 宿主机上的原生 HBase Java Client 需要以管理员身份编辑：

```text
C:\Windows\System32\drivers\etc\hosts
```

添加：

```text
127.0.0.1 hbase-master
127.0.0.1 hbase-regionserver-1
127.0.0.1 hbase-regionserver-2
127.0.0.1 hbase-regionserver-3
```

客户端至少需要以下配置：

```xml
<property>
  <name>hbase.zookeeper.quorum</name>
  <value>localhost</value>
</property>
<property>
  <name>hbase.zookeeper.property.clientPort</name>
  <value>2181</value>
</property>
```

RegionServer 分别发布固定 RPC 端口 `16021`、`16022`、`16023`。HMaster RPC 端口为 `16000`。

## 修改配置

核心 XML、环境和日志配置位于各目录的 `config/` 下，并逐文件只读挂载进容器。修改配置后执行：

```bash
docker compose restart
```

修改 `.env` 中的 JVM 堆参数后需要重建/重建容器：

```bash
docker compose up -d --force-recreate
```

## 常见问题

- **NameNode 不应重复格式化**：启动脚本只在 named volume 中不存在 `VERSION` 时格式化。
- **服务启动较慢**：首次下载和构建镜像需要较长时间；HBase 会等待 HDFS 安全模式退出和 ZooKeeper 可用。
- **宿主机客户端无法连接 RegionServer**：确认 `hosts` 条目、端口映射和 Windows 防火墙。
- **端口冲突**：两个 Compose 默认使用同一组宿主机端口，请先停止另一套集群，或在 `.env` 中修改端口。

本项目面向课程、实验和本地开发，不是生产高可用部署。
