# syntax=docker/dockerfile:1
FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS target
RUN apk add --no-cache 'openssh-server>=10.3_p1-r2' openssh-keygen && \
    addgroup -g 10001 student && adduser -D -u 10001 -G student -s /bin/sh student && \
    printf 'student:%s\n' "$(head -c 48 /dev/urandom | base64 | tr -d '\n')" | chpasswd && \
    mkdir -p /srv/lab /run/sshd && chmod 0755 /srv/lab
COPY sshd_config /etc/ssh/sshd_config
COPY entrypoint.sh /usr/local/bin/lab-entrypoint
COPY case_evidence.txt /srv/lab/case_evidence.txt
RUN chmod 0755 /usr/local/bin/lab-entrypoint && chmod 0644 /srv/lab/case_evidence.txt
EXPOSE 2222
ENTRYPOINT ["/usr/local/bin/lab-entrypoint"]

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS analyst
ARG LAB_UID=1000
ARG LAB_GID=1000
RUN apk add --no-cache openssh-client nmap nmap-scripts && \
    if [ "$LAB_UID" != 0 ]; then addgroup -g "$LAB_GID" analyst && adduser -D -H -u "$LAB_UID" -G analyst -s /bin/sh analyst; fi
WORKDIR /tmp
ENTRYPOINT []
CMD ["/bin/sh"]
