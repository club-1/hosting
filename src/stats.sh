#!/bin/sh -e
# some stats about the server

cat <<-EOF
_       ___        ______  ______        ___       __
 )  ____) (__    __)    /  \    (__    __)  )  ____) 
(  (___      |  |      /    \      |  |    (  (___   
 \___  \     |  |     /  ()  \     |  |     \___  \  
 ____)  )    |  |    |   __   |    |  |     ____)  ) 
(      (_____|  |____|  (__)  |____|  |____(      (__

EOF

# membres
echo -e "\n[MEMBRES]"

membres=$(cat /var/compta/user-contacts.tsv | wc -l)
echo "membres: $membres"

prez=$(cat /var/www/members-presentation/cache.json | jq '.renderedCounter')
echo "présentations: $prez"

webring=$(cat /var/www/members-presentation/webring.json | jq -r '.urls | length')
echo "sites dans le webring: $webring"

# sites
echo -e "\n[SITES]"

websites="$(websites)"
sites=$(echo "$websites" | wc -l)
echo "nombres de sites hébergés: $sites"

subdomains=$(echo "$websites" | grep ".club1.fr" | wc -l)
echo " | sous-domaines de club1: $subdomains"

let others=$sites-$subdomains
echo " | autres: $others"

spm=$(echo "scale=2; $sites/$membres" | bc)
echo "moyenne de sites par membres: $spm"

# system
echo -e "\n[SYSTÈME]"
. /etc/os-release
echo "système d'exploitation: $PRETTY_NAME"
spcent=$(df -h --output=pcent / | tail -1 | xargs)
susedh=$(df -h --output=used / | tail -1 | xargs)
echo "usage du SSD système: $susedh ($spcent)"

# stockage
echo -e "\n[STOCKAGE]"

# disk usage (xargs is using for trimming whitespaces)
pcent=$(df -h --output=pcent /home | tail -1 | xargs)
usedh=$(df -h --output=used /home | tail -1 | xargs)
echo "usage du SSD /home: $usedh ($pcent)"

# usage par membre
used=$(df --output=used /home | tail -1 | xargs)
upm=$(echo "scale=3; $used/$membres/(2^20)" | bc)
echo "usage moyen par membre: $upm Go"

# compta
echo -e "\n[COMPTA]"

balance=$(compta-voir -bx)
echo "balance: $balance €"

unpaid=$(compta-voir -u -c adhesion -t | wc -l)
echo "adhésions non-réglées: $unpaid"

# newsletter
echo -e "\n[NEWSLETTER]"

inscriptions=$(cat /var/nouvelles/.config/newsletter/emails | wc -l)
echo "inscriptions: $inscriptions"
