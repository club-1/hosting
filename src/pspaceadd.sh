#!/bin/bash
DIR="${BASH_SOURCE%/*}"
. "$DIR/../lib/club1/functions.sh"

usage() {
	echo "Usage:"
	echo "  pspaceadd [options] <login> <address> [address]..."
	echo ""
	echo "Options:"
	echo "  -h    Show help."
	echo "  -s    With shell."
	echo "  -m    With MariaDb MySql account."
	echo "  -f    With FPM pool."
	echo "  -q    Quiet."
	exit 0
}

optstring="hsmfq"

tryRoot
parse $optstring $@
loginGet
[ -z ${params[1]} ] && usage

verbose "create user $login"
nextuid=$(ldapnextuid)
password=$(passGen)
# ldapadduser uses the command defined in /etc/ldapscripts/ldapscripts.conf
# to generate a password, which is set to "echo $CLUB1_PASSWORD".
export CLUB1_PASSWORD="$password"
ldapaddgroup $login $nextuid
ldapadduser $login $login $nextuid
mkhomedir_helper $login
chgrp home /home/$login
chmod 750 /home/$login

[[ -n ${options[s]} ]] && shellAdd
[[ -n ${options[m]} ]] && sqlUserAdd
[[ -n ${options[f]} ]] && phpfpmpoolAdd

compta-ajouter -c adhesion -m +35 -i "adhésion $login" -y
contactAdd "${params[@]:1}"
newAccountEmailSend "${params[@]:1}"

exit 0
