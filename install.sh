#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
  echo "This installer must be run as root"
  exit 1
fi

PACKAGES_TO_INSTALL=(
  gnupg2 
  curl
)

apt update
apt install -y "${PACKAGES_TO_INSTALL[@]}"

for pkg in "${PACKAGES_TO_INSTALL[@]}"; do
  if ! dpkg -s "$pkg" &>/dev/null; then
    echo "Error: Package $pkg did not install properly"
    # Remove ALL packages in the list
    apt remove -y "${PACKAGES_TO_INSTALL[@]}" &>/dev/null
    apt autoremove -y &>/dev/null
    exit 1
  fi
done

curl -o setup-repos.sh https://raw.githubusercontent.com/webmin/webmin/master/setup-repos.sh
bash ./setup-repos.sh

apt update
apt install webmin --install-recommends -y

if ! dpkg -s "webmin" &>/dev/null; then
  echo "Error: Package webmin did not install properly"
  # Remove ALL packages in the list
  apt remove -y webmin &>/dev/null
  apt autoremove -y &>/dev/null
  exit 1
fi