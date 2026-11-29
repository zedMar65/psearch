#!/bin/bash

!{_flags_}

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
                !{_case_}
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
!{_find_}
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

