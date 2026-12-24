#!/usr/bin/env bash

env_f="$1"
shift
cmd_and_args=( "$@" )

mapfile -t file_lines < <(dos2unix < "$env_f")

# Convert PATH to Unix-style so we can actually find stuff with PATH
# Rest assured, Git Bash will convert it back for us.
for lineno in "${!file_lines[@]}" ; do
  line="${file_lines[$lineno]}"
  if [[ "$line" == "PATH="* ]] ; then
    file_lines[lineno]="PATH=$(echo "$line" | tail -c +6 | cygpath -u -p -f -)"
  fi
  #echo "${file_lines[$lineno]}"
done
#echo "${cmd_and_args[@]}"

env "${file_lines[@]}" "${cmd_and_args[@]}"
