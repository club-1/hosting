#!/bin/bash -e

usage () {
    cat <<'EOF'
_       ___        ______  ______        ___       __
 )  ____) (__    __)    /  \    (__    __)  )  ____) 
(  (___      |  |      /    \      |  |    (  (___   
 \___  \     |  |     /  ()  \     |  |     \___  \  
 ____)  )    |  |    |   __   |    |  |     ____)  ) 
(      (_____|  |____|  (__)  |____|  |____(      (__
                                  
Print some stats about the server

Usage:

    stats [-F FORMAT]

    -F FORMAT   define output format
                can be 'txt' (default), 'csv' or 'json'
    
    -h          print this help

EOF
}

format=txt


while getopts 'F:h!' opt
do
    case $opt in
        F)
            format="$OPTARG"
        ;;

        h)
            usage
            exit
		;;
        
        ?)
            usage
            exit 1
		;;
    esac
done


userCount=$(cat /var/compta/user-contacts.tsv | wc -l)
presentationCount=$(cat /var/www/members-presentation/cache.json | jq '.renderedCounter')

websites="$(websites)"
websiteCount=$(echo "$websites" | wc -l)
subdomainsCount=$(echo "$websites" | grep -c ".club1.fr")
otherCount=$((websiteCount - subdomainsCount))
sitePerUser=$(echo "scale=2; $websiteCount/$userCount" | bc)

# shellcheck source=/dev/null
. /etc/os-release
os="$NAME"
version="$VERSION_ID"
codename="$VERSION_CODENAME"

# disk usage (xargs is using for trimming whitespaces)
sysDiskUsagePcent=$(df -h --output=pcent / | tail -1 | xargs)
sysDiskUsagePcent="${sysDiskUsagePcent%\%}"
sysDiskUsage=$(df -h --output=used / | tail -1 | xargs)
sysDiskUsageRaw=$(df --output=used / | tail -1 | xargs)
sysDiskUsageGiga=$(echo "scale=0; $sysDiskUsageRaw/(2^20)" | bc)

userDiskUsagePcent=$(df -h --output=pcent /home | tail -1 | xargs)
userDiskUsagePcent="${userDiskUsagePcent%\%}"
userDiskUsage=$(df -h --output=used /home | tail -1 | xargs)
userDiskUsageRaw=$(df --output=used /home | tail -1 | xargs)
userDiskUsageGiga=$(echo "scale=0; $userDiskUsageRaw/(2^20)" | bc)

diskUsagePerUser=$(echo "scale=2; $userDiskUsageRaw/$userCount/(2^20)" | bc)

comptaBalance=$(compta-voir -bx)
comptaUnpaidCount=$(compta-voir -u -c adhesion -t | wc -l)

nlSubscribeCount=$(cat /var/nouvelles/.config/newsletter/emails | wc -l)

csv () {
    echo "$userCount,$presentationCount,$diskUsagePerUser,$websiteCount,$subdomainsCount,$otherCount,$sitePerUser,$os,$version,$sysDiskUsagePcent,$sysDiskUsageGiga,$userDiskUsagePcent,$userDiskUsageGiga,$comptaBalance,$comptaUnpaidCount,$nlSubscribeCount"
}

json () {
    json=$(jq --null-input \
        --arg userCount "$userCount" \
        --arg presentationCount "$presentationCount" \
        --arg diskUsagePerUser "$diskUsagePerUser" \
        --arg websiteCount "$websiteCount" \
        --arg subdomainsCount "$subdomainsCount" \
        --arg otherCount "$otherCount" \
        --arg sitePerUser "$sitePerUser" \
        --arg os "$os" \
        --arg version "$version" \
        --arg sysDiskUsagePcent "$sysDiskUsagePcent" \
        --arg sysDiskUsage "$sysDiskUsageGiga" \
        --arg userDiskUsagePcent "$userDiskUsagePcent" \
        --arg userDiskUsage "$userDiskUsageGiga" \
        --arg comptaBalance "$comptaBalance" \
        --arg comptaUnpaidCount "$comptaUnpaidCount" \
        --arg nlSubscribeCount "$nlSubscribeCount" \
        '{
            "user": {
                "total": $userCount|tonumber,
                "presentation": $presentationCount|tonumber,
                "averageDisk": $diskUsagePerUser|tonumber,
            },
            "website": {
                "total": $websiteCount|tonumber,
                "subdomain": $subdomainsCount|tonumber,
                "other": $otherCount|tonumber,
                "perUser": $sitePerUser|tonumber,
            },
            "system": {
                "os": $os,
                "version": $version|tonumber,
            },
            "disk": {
                "system": {
                        "usage": $sysDiskUsage|tonumber,
                        "pcent": $sysDiskUsagePcent|tonumber,
                },
                "home": {
                    "usage": $userDiskUsage|tonumber,
                    "pcent": $userDiskUsagePcent|tonumber,
                },
            },
            "compta": {
                "balance": $comptaBalance|tonumber,
                "unpaid": $comptaUnpaidCount|tonumber,
            },
            "newsletter": {
                "subscribed": $nlSubscribeCount|tonumber,
            },
        }')
    echo "$json"
}


txt () {
    cat <<EOF
[MEMBRES]
membres: $userCount
présentations: $presentationCount

[SITES]
total de sites hébergés: $websiteCount
sous-domaines de club1: $subdomainsCount
autres: $otherCount
moyenne de sites par membres: $sitePerUser

[SYSTÈME]
système d'exploitation: $os $version ($codename)
usage du SSD système: $sysDiskUsageGiga Go ($sysDiskUsagePcent%)

[STOCKAGE]
usage du SSD /home: $sysDiskUsageGiga Go ($userDiskUsagePcent%)
usage moyen par membre: $diskUsagePerUser Go

[COMPTA]
balance: $comptaBalance €
adhésions non-réglées: $comptaUnpaidCount

[NEWSLETTER]
inscriptions: $nlSubscribeCount
EOF
}

case "$format" in
    json)
        json
        ;;
    txt)
        txt
        ;;
    csv)
        csv
        ;;
    *)
        echo 'not a valid format'
        usage
        exit 1
        ;;
esac
