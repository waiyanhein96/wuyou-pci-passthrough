#!/bin/bash

# ===============================
# WuYou PCI Passthrough Tool
# Hacker Blue Edition
# ===============================

# Colors
BLUE="\033[38;5;45m"
CYAN="\033[38;5;51m"
GREEN="\033[38;5;82m"
RED="\033[38;5;196m"
YELLOW="\033[38;5;226m"
RESET="\033[0m"

# Logo
clear
echo -e "${CYAN}"
cat << "EOF"
██╗    ██╗██╗   ██╗██╗   ██╗ ██████╗ ██╗   ██╗
██║    ██║██║   ██║╚██╗ ██╔╝██╔═══██╗██║   ██║
██║ █╗ ██║██║   ██║ ╚████╔╝ ██║   ██║██║   ██║
██║███╗██║██║   ██║  ╚██╔╝  ██║   ██║██║   ██║
╚███╔███╔╝╚██████╔╝   ██║   ╚██████╔╝╚██████╔╝
 ╚══╝╚══╝  ╚═════╝    ╚═╝    ╚═════╝  ╚═════╝
EOF
echo -e "${BLUE}        WuYou · PCI Passthrough Manager${RESET}"
echo -e "${BLUE}        Hacker Blue Edition${RESET}"
echo ""

# Root check
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[ERROR] Please run this script as root.${RESET}"
  exit 1
fi

# Menu
echo -e "${CYAN}Choose an option:${RESET}"
echo -e "${GREEN}1) Enable PCI Passthrough${RESET}"
echo -e "${YELLOW}2) Disable PCI Passthrough (Restore)${RESET}"
echo -e "${RED}0) Exit${RESET}"
echo ""
read -rp "Enter your choice: " CHOICE

GRUB_FILE="/etc/default/grub"

enable_iommu() {
  CPU_TYPE=$1

  if [ "$CPU_TYPE" == "intel" ]; then
    IOMMU_PARAM="intel_iommu=on iommu=pt"
  else
    IOMMU_PARAM="amd_iommu=on iommu=pt"
  fi

  echo -e "${BLUE}[INFO] Enabling IOMMU for ${CPU_TYPE^^}...${RESET}"

  sed -i \
    "s/GRUB_CMDLINE_LINUX_DEFAULT=\"/GRUB_CMDLINE_LINUX_DEFAULT=\"${IOMMU_PARAM} /" \
    "$GRUB_FILE"

  update-grub
  update-initramfs -u -k all

  echo -e "${GREEN}[SUCCESS] PCI Passthrough enabled.${RESET}"
  reboot_prompt
}

disable_iommu() {
  echo -e "${YELLOW}[INFO] Restoring GRUB configuration...${RESET}"

  sed -i \
    "s/intel_iommu=on iommu=pt//g; s/amd_iommu=on iommu=pt//g" \
    "$GRUB_FILE"

  update-grub
  update-initramfs -u -k all

  echo -e "${GREEN}[SUCCESS] PCI Passthrough disabled.${RESET}"
  reboot_prompt
}

reboot_prompt() {
  echo ""
  read -rp "Reboot now? (y/n): " REBOOT
  if [[ "$REBOOT" =~ ^[Yy]$ ]]; then
    echo -e "${BLUE}[INFO] Rebooting...${RESET}"
    reboot
  else
    echo -e "${YELLOW}[INFO] Reboot skipped. Please reboot manually.${RESET}"
  fi
}

case "$CHOICE" in
  1)
    echo ""
    echo -e "${CYAN}Select CPU type:${RESET}"
    echo -e "${GREEN}1) Intel${RESET}"
    echo -e "${GREEN}2) AMD${RESET}"
    read -rp "Enter your choice: " CPU_CHOICE

    case "$CPU_CHOICE" in
      1) enable_iommu "intel" ;;
      2) enable_iommu "amd" ;;
      *)
        echo -e "${RED}[ERROR] Invalid CPU choice.${RESET}"
        exit 1
        ;;
    esac
    ;;
  2)
    disable_iommu
    ;;
  0)
    echo -e "${BLUE}Bye 👋${RESET}"
    exit 0
    ;;
  *)
    echo -e "${RED}[ERROR] Invalid option.${RESET}"
    exit 1
    ;;
esac
