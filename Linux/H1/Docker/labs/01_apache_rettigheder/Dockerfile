FROM debian:bookworm-slim
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends apache2 curl \
    && groupadd apache_demo_lukket \
    && rm -rf /var/lib/apt/lists/*
COPY apache.conf /etc/apache2/sites-available/000-default.conf
COPY seed.sh /usr/local/bin/seed_lab.sh
COPY entrypoint.sh /usr/local/bin/start_lab.sh
RUN chmod 755 /usr/local/bin/seed_lab.sh /usr/local/bin/start_lab.sh
EXPOSE 80
ENTRYPOINT ["/usr/local/bin/start_lab.sh"]
