#!/bin/bash

readonly FLAG_pacman=$((1 << 0))
readonly FLAG_flatpak=$((1 << 1))
readonly FLAG_snap=$((1 << 2))

ALL_FLAG=$((FLAGS | FLAG_pacman| FLAG_flatpak| FLAG_snap))
FLAGS=0
RES_F="/tmp/RES_amkdlwmdkawmdaawmdmlkdam"
ERR_F="/tmp/Err_ndalwjdnanafafcdjsnajken" #if it collides, not my fault, did everything I could
MUTE=0
RES_OUT=""
ERR_OUT=""
ERR_BUF=""

parse_args(){
    for i in $@; do
        case $i in
            -a|--all)
                FLAGS=$ALL_FLAG
                shift
                ;;
            -E=*|--error=*)
                ERR_OUT="${i#*=}"
                shift
                ;;
            -O*|--output*)
                RES_OUT="${i#*=}"
                shift
                ;;
            -M*|--mute*)
                MUTE=1
                shift
                ;;
            -K=*|--keyword=*)
                KEYWORD="${i#*=}"
                shift
                ;;
--pacman|-p) FLAGS=$(($FLAGS|$FLAG_pacman));        shift ;;
--flatpak|-f) FLAGS=$(($FLAGS|$FLAG_flatpak));        shift ;;
--snap|-s) FLAGS=$(($FLAGS|$FLAG_snap));        shift ;;
            -*)
                if [ "$i" == "--*" ] || [ ${#i} -eq 2 ]; then
                    :
                else
                    MEOW=""
                    for (( j=1; j<${#i}; j++ )); do
                        MEOW+=" -${i:$j:1}"
                    done
                    parse_args "$MEOW"
                fi
                shift
                ;;
            -*|--*)
                echo "Unknown option $i"
                exit 1
                ;;
            *)
                ;;
        esac
    done
}

spinner() {
    local PID=$1 i=1 sp="/-\|"
    if [ $MUTE -eq 0 ]; then
        printf ' '
        while kill -0 "$PID" 2>/dev/null; do
            printf '\r%s' "$2 ${sp:i++%${#sp}:1}"
            sleep 0.1
        done
        printf '\b \b'   # wipe the spinner char
        if [ -e "$ERR_F" ]; then
            ERROR=$(<$ERR_F)
        else
            ERROR=""
        fi
        if [ "$ERROR" == "" ]; then
            printf "\e[0;92m✓\e[0m\n"
        else
            printf "\e[0;91m×\e[0m, errors:\n%s\n" "$ERROR"
        fi
    fi
    if [ -e "$ERR_F" ]; then
        ERROR=$(<$ERR_F)
        if [[ "$ERROR" == "" ]]; then
            :
        else
            ERR_BUF="$ERR_BUF\n\n$2:\n$ERROR"
        fi
    fi
}

#search
parse_args "$@"
echo "{" > $RES_F
if (( ( $FLAG_pacman & $FLAGS ) == $FLAG_pacman ));        then
echo pacman:[ >> $RES_F
        pacman -Qqs $KEYWORD 1>> $RES_F 2> $ERR_F &        
spinner $! "pacman "
 wait $!        
echo ], >> $RES_F
        
fi
if (( ( $FLAG_flatpak & $FLAGS ) == $FLAG_flatpak ));        then
echo flatpak:[ >> $RES_F
        flatpak list --columns=application | grep $KEYWORD 1>> $RES_F 2> $ERR_F &        
spinner $! "flatpak "
 wait $!        
echo ], >> $RES_F
        
fi
if (( ( $FLAG_snap & $FLAGS ) == $FLAG_snap ));        then
echo snap:[ >> $RES_F
        snap list | grep $KEYWORD | awk 'NR > 1 {print $1}' 1>> $RES_F 2> $ERR_F &        
spinner $! "snap "
 wait $!        
echo ], >> $RES_F
        
fi
echo "}" >> $RES_F

#print
if [ $MUTE -eq 0 ]; then
    printf "\nResults:\n"
    cat $RES_F
fi

#clean
if [ -e "$RES_F" ]; then
    if [[ "$RES_OUT" == "" ]]; then
        rm $RES_F
    else
        mv $RES_F $RES_OUT
    fi
fi

if [[ "$ERR_BUF" == "" ]]; then
    :
else
    printf "$ERR_BUF" > $ERR_F
fi


if [ -e "$ERR_F" ]; then
    if [[ "$ERR_OUT" == "" ]]; then
        rm $ERR_F
    else
        mv $ERR_F $ERR_OUT
    fi
fi

