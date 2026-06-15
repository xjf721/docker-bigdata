FROM eclipse-temurin:11-jre-jammy

ARG HADOOP_VERSION=3.4.3
ARG HADOOP_URL=https://downloads.apache.org/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz

ENV JAVA_HOME=/opt/java/openjdk \
    HADOOP_HOME=/opt/hadoop \
    HADOOP_CONF_DIR=/opt/hadoop/etc/hadoop \
    HDFS_NAMENODE_USER=hadoop \
    HDFS_DATANODE_USER=hadoop \
    HDFS_SECONDARYNAMENODE_USER=hadoop \
    YARN_RESOURCEMANAGER_USER=hadoop \
    YARN_NODEMANAGER_USER=hadoop \
    PATH=/opt/hadoop/bin:/opt/hadoop/sbin:${PATH}

RUN sed -i 's#http://archive.ubuntu.com/ubuntu#https://mirrors.tuna.tsinghua.edu.cn/ubuntu#g; s#http://security.ubuntu.com/ubuntu#https://mirrors.tuna.tsinghua.edu.cn/ubuntu#g' /etc/apt/sources.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends bash ca-certificates curl procps netcat-openbsd tini \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10000 hadoop \
    && useradd --uid 10000 --gid hadoop --create-home --shell /bin/bash hadoop

RUN curl -fSL "${HADOOP_URL}" -o /tmp/hadoop.tar.gz \
    && curl -fSL "${HADOOP_URL}.sha512" -o /tmp/hadoop.tar.gz.sha512 \
    && cd /tmp \
    && sed -i 's#hadoop-[^ ]*\.tar\.gz#/tmp/hadoop.tar.gz#' hadoop.tar.gz.sha512 \
    && sha512sum -c hadoop.tar.gz.sha512 \
    && tar -xzf hadoop.tar.gz -C /opt \
    && mv "/opt/hadoop-${HADOOP_VERSION}" "${HADOOP_HOME}" \
    && rm /tmp/hadoop.tar.gz /tmp/hadoop.tar.gz.sha512 \
    && mkdir -p /data/hdfs/namenode /data/hdfs/datanode /data/yarn/local /data/yarn/logs \
    && chown -R hadoop:hadoop "${HADOOP_HOME}" /data /home/hadoop

COPY --chown=hadoop:hadoop scripts/entrypoint.sh /usr/local/bin/hadoop-entrypoint

RUN chmod +x /usr/local/bin/hadoop-entrypoint

USER hadoop
WORKDIR /home/hadoop

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/hadoop-entrypoint"]
CMD ["help"]
