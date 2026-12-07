FROM docker.io/calciumion/new-api:v1.0.0-rc.52@sha256:3015ce453f9a0cc1b4f332e145b5006a813f0b9a03e7c7573fde9a6ae528f015

ENV DEFAULT_LANGUAGE=zh-CN \
    SQL_MAX_OPEN_CONNS=8 \
    SQL_MAX_IDLE_CONNS=2

COPY --chmod=755 start-new-api.sh /usr/local/bin/start-new-api
ENTRYPOINT ["/usr/local/bin/start-new-api"]
