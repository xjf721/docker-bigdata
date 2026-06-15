# syntax=docker/dockerfile:1.7

ARG HADOOP_IMAGE=xjf721/hadoop:3.4.3
FROM ${HADOOP_IMAGE}

ARG HBASE_VERSION=2.5.14
ARG HBASE_URL=https://mirrors.tuna.tsinghua.edu.cn/apache/hbase/${HBASE_VERSION}/hbase-${HBASE_VERSION}-hadoop3-bin.tar.gz
ARG HBASE_CHECKSUM_URL=https://archive.apache.org/dist/hbase/${HBASE_VERSION}/hbase-${HBASE_VERSION}-hadoop3-bin.tar.gz.sha512

ENV HBASE_HOME=/opt/hbase \
    HBASE_CONF_DIR=/opt/hbase/conf \
    PATH=/opt/hbase/bin:${PATH}

USER root

RUN --mount=type=cache,id=hbase-downloads,target=/var/cache/hbase \
    curl -fSL --retry 5 --retry-all-errors -C - "${HBASE_URL}" -o /var/cache/hbase/hbase.tar.gz \
    && curl -fSL --retry 5 --retry-all-errors "${HBASE_CHECKSUM_URL}" -o /tmp/hbase.tar.gz.sha512 \
    && expected="$(sed '1s/^[^:]*://' /tmp/hbase.tar.gz.sha512 | tr -d '[:space:]')" \
    && echo "${expected}  /var/cache/hbase/hbase.tar.gz" | sha512sum -c - \
    && tar -xzf /var/cache/hbase/hbase.tar.gz -C /opt \
    && mv "/opt/hbase-${HBASE_VERSION}-hadoop3" "${HBASE_HOME}" \
    && rm /tmp/hbase.tar.gz.sha512 \
    && chown -R hadoop:hadoop "${HBASE_HOME}"

COPY --chown=hadoop:hadoop scripts/entrypoint.sh /usr/local/bin/hbase-entrypoint

RUN chmod +x /usr/local/bin/hbase-entrypoint

USER hadoop

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/hbase-entrypoint"]
CMD ["help"]
