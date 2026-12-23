#!/bin/sh

# keep going even if the session is gone (like broken ssh after glibc change)
trap '' HUP

echo "running id: $(id)" | logger -t contelia_upgrade

wpkg_upgrade() {
  local result=1
  local log="/tmp/contelia_upgrade.log"

  local sources="/boot/sources.list"
  local backup="/tmp/sources.list.update"

  cp -f "$sources" "$backup" || return 1
  echo "wpkg file:///tmp/contelia_update/ rpiz2w/" >"$sources" || return 1

  if (wpkg --update 2>&1 | tee -a "$log") && \
     (wpkg --upgrade 2>&1 | tee -a "$log") && \
     (wpkg --autoremove 2>&1 | tee -a "$log")
  then
    result=0
  fi

  cat "$log" | logger -t contelia_upgrade
  rm -rf "$log"

  mv -f "$backup" "$sources"
  return $result
}

if wpkg_upgrade; then
  echo "reboot after upgrade" | logger -s -t contelia_upgrade
  nohup reboot -d 5 >/dev/null &
  exit 0
fi

echo "upgrade error" | logger -s -t contelia_upgrade
exit 1