#!/bin/bash -e
# wrapper used to send club1 official newsletter

usage () {
    echo 'usage: newsletter-club1 NUMBER'
}


if test -z "$1"
then
    echo 'missing argument'
    usage
    exit 1
fi

if test "$1" = '-h' || test "$1" = '--help'
then
    usage
    exit 0
fi

if [[ ! "$1" =~ ^[0-9]+$ ]]
then
    echo 'argument is not a valid number'
    usage
    exit 1
fi

# path='var/www/club1.fr/database/pages/club1/'
path="$HOME/documents/web/wcms/database/pages/vv/"
number=$(printf "%03d" "$1")

file="$path$number.json"

if test ! -f "$file"
then
    echo "newsletter file '$file' does not exist"
    exit 1
fi

content=$(cat "$file" | jq -r '.content')


sudo -u nouvelles echo "$content" | newsletter send "Newsletter $number"
