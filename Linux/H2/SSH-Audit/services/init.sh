#!/bin/sh
set -eu
case "${LAB_PROFILE:-baseline}" in baseline|hardened) ;; *) exit 1 ;; esac
secret="$(cat /run/secrets/student_password)"
test -n "$secret"
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -v "student_password=$secret" <<'SQL'
CREATE ROLE student LOGIN PASSWORD :'student_password' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
CREATE TABLE inventory (asset text PRIMARY KEY, category text, status text);
INSERT INTO inventory VALUES ('DEMO-01','web','online'),('DEMO-02','database','online');
CREATE TABLE payroll_demo (record text PRIMARY KEY, department text, amount numeric);
INSERT INTO payroll_demo VALUES ('SYNTH-01','Fictional Finance',100),('SYNTH-02','Fictional Operations',200);
REVOKE ALL ON inventory, payroll_demo FROM PUBLIC;
GRANT CONNECT ON DATABASE lab TO student;
GRANT USAGE ON SCHEMA public TO student;
GRANT SELECT ON inventory TO student;
SQL
if [ "$LAB_PROFILE" = baseline ]; then
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -c 'GRANT SELECT ON payroll_demo TO student;'
fi
