#!/bin/bash

PROXY="YOUR_PROXY"

# CZ Names and surnames to test the DB.
NAMES=(Lukas Jan Jakub Tomas Denis Saige Bowen Amelie Marceline Saoirse Dilan Jolene Keily Maxton Kase Kashton Zoe Bexley Analia Kyree Nyla Dakari Salem Henley Dalary Ansley Scout Giavanna Aspyn Martin Filip David Jaroslav Jiri Marek Ales Petr Pavel Michal)
SURNAMES=(Novak Svoboda Novotny Pedrillo Denmo Vrotak Cera Cerkak Davak Latok Dadol Eladf Efad Dgfd Dkrte Jlfgd Krewtr Kwdstds Dvorak Cerny Prochazka Kucera Marek Benes)
DOMAINS=(gmail.com outlook.com yahoo.com seznam.cz post.cz)

# Headers and cookies
UA='Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/145.0.0.0 Safari/537.36'
COOKIE='YOUR_COOKIE'

# URL
TARGET_URL='YOUR_TARGET_URL'

while true; do
    # Data generation
    RND_NAME=${NAMES[$RANDOM % ${#NAMES[@]}]}
    RND_SURNAME=${SURNAMES[$RANDOM % ${#SURNAMES[@]}]}
    RND_DOM=${DOMAINS[$RANDOM % ${#DOMAINS[@]}]}
    RND_STR=$(head /dev/urandom | tr -dc a-z | head -c 4)

    # Email
    EMAIL="${RND_NAME,,}.${RND_STR}${RANDOM:0:3}@${RND_DOM}"

    # Random CZ phone number
    PREFIX=$(shuf -e 602 603 604 605 606 607 608 610 720 721 722 723 724 731 773 774 -n 1)
    SUFFIX=$(shuf -i 100000-999999 -n 1)
    PHONE="%2B420${PREFIX}${SUFFIX}"

    echo "--- TESTING: $RND_NAME $RND_SURNAME | $EMAIL | $PHONE ---"

    # Starting bombardier using the proxy.
    docker run --rm \
        -e http_proxy="$PROXY" \
        -e https_proxy="$PROXY" \
        alpine/bombardier -c 15 -d 60s -k \
        -m POST \
        -H "User-Agent: $UA" \
        -H "Cookie: $COOKIE" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        -H "Origin: YOUR_ORIGIN" \
        -H "Referer: YOUR_REFERER" \
        -H "Accept-Language: en-US,en;q=0.9" \
        -H "Sec-Ch-Ua: \"Chromium\";v=\"145\", \"Not:A-Brand\";v=\"99\"" \
        -H "Sec-Ch-Ua-Platform: \"Linux\"" \
        -b "name=$RND_NAME&surname=$RND_SURNAME&phone=$PHONE&email=$EMAIL&country=CZ" \
        "$TARGET_URL"

    echo "Waiting for 3 secs..."
    sleep 3
done