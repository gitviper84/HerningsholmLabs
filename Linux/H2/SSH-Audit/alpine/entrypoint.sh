#!/bin/sh
set -eu
minimum=10.3_p1-r2
actual="$(apk info --no-network -v | sed -n 's/^openssh-server-//p' | head -n 1)"
test -n "$actual"
case "$(apk version --no-network -t "$actual" "$minimum")" in '='|'>') ;; *) echo "Refusing an unpatched SSH package" >&2; exit 1 ;; esac
install -d -m 0755 /run/sshd
test -f /run/student.pub
# Only a public key enters the target.
install -m 0644 /run/student.pub /run/sshd/authorized_keys
ssh-keygen -q -t ed25519 -N '' -f /run/sshd/ssh_host_ed25519_key
/usr/sbin/sshd -t -f /etc/ssh/sshd_config
exec /usr/sbin/sshd -D -e -f /etc/ssh/sshd_config
