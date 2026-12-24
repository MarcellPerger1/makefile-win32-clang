#!/usr/bin/env bash

get_vswhere_maybe() {
  local root="$1"
  local f="$root/Microsoft Visual Studio/Installer/vswhere.exe"
  if [ -f "$f" ] ; then
    VSWHERE_EXE="$f"
    return 0
  else
    return 1
  fi
}

main() {
  if ! {
    get_vswhere_maybe "$(printenv "ProgramFiles(x86)")" ||
    get_vswhere_maybe "$(printenv "ProgramFiles")" ||
    get_vswhere_maybe "/c/Program Files (x86)" ||
    get_vswhere_maybe "/c/Program Files"
  }; then
    echo "Cannot find vswhere.exe (is MSVC installed?)" >&2
    return 1
  fi
  # XXX: Note this assumes x86_64
  local component_name="Microsoft.VisualStudio.Component.VC.Tools.x86.x64"
  if ! VCVARSALL_BAT=$("$VSWHERE_EXE" \
    -nologo \
    -products "*" \
    -requires "$component_name" \
    -find "VC/Auxiliary/Build/vcvarsall.bat" \
    -prerelease \
    -latest \
    -utf8)
  then
    echo "vswhere.exe failed, details below:" >&2
    # this is the output (MS put error message into stdout coz they're stupid)
    echo "$VCVARSALL_BAT" >&2
    return 1
  fi
  errfile=$(mktemp)
  local new_env  # Holy trial and error below
  if ! new_env="$(cmd //c call "$VCVARSALL_BAT" x64 "1>&2" "&&" set 2>"$errfile")" ; then
    echo "vcvarsall.bat failed, details below:" >&2
    cat "$errfile" >&2
    rm -f "$errfile"
    return 1
  fi
  rm -f "$errfile"

  echo "$new_env"
}

main
exit $?
