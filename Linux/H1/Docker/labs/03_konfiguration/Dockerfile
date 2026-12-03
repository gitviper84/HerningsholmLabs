FROM httpd:2.4
COPY index.html /usr/local/apache2/htdocs/index.html
COPY lab.conf /usr/local/apache2/conf/extra/lab.conf
RUN printf '\nInclude conf/extra/lab.conf\n' >> /usr/local/apache2/conf/httpd.conf
