ARG BASE_IMAGE=fnos:trim-rootfs
FROM ${BASE_IMAGE}

COPY start-fnos /usr/local/sbin/start-fnos
RUN chmod 0755 /usr/local/sbin/start-fnos

ENTRYPOINT ["/usr/local/sbin/start-fnos"]
