FROM eclipse-temurin:17-jre

# 受影响的 Nu Html Checker 版本（npm 包 vnu-jar）；修复版 26.12.22
ARG VNU_VERSION=26.12.17

RUN set -eux; \
    curl -fsSL "https://registry.npmjs.org/vnu-jar/-/vnu-jar-${VNU_VERSION}.tgz" -o /tmp/vnu-jar.tgz; \
    tar -xzf /tmp/vnu-jar.tgz -C /tmp; \
    cp /tmp/package/build/dist/vnu.jar /vnu.jar; \
    rm -rf /tmp/vnu-jar.tgz /tmp/package

COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

EXPOSE 8888
ENTRYPOINT ["/entrypoint.sh"]
