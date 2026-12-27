FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS web
ARG LAB_PROFILE=baseline
RUN apk add --no-cache busybox-extras
COPY index.html /www/index.html
COPY report.csv /www/reports/report.csv
RUN case "$LAB_PROFILE" in baseline) : ;; hardened) rm -f /www/reports/report.csv ;; *) exit 1 ;; esac
USER 10001:10001
EXPOSE 8080
CMD ["/bin/busybox-extras","httpd","-f","-p","8080","-h","/www"]

FROM postgres:17-alpine@sha256:84962f84a57fd2e6333de040999ad81cb6497e10bbf428579955fec06c5db325 AS database
COPY init.sh /docker-entrypoint-initdb.d/10-lab.sh
RUN chmod 0755 /docker-entrypoint-initdb.d/10-lab.sh

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS analyst
ARG LAB_UID=1000
ARG LAB_GID=1000
RUN apk add --no-cache curl postgresql17-client nmap nmap-scripts && \
    if [ "$LAB_UID" != 0 ]; then addgroup -g "$LAB_GID" analyst && adduser -D -H -u "$LAB_UID" -G analyst -s /bin/sh analyst; fi
WORKDIR /tmp
ENTRYPOINT []
CMD ["/bin/sh"]
