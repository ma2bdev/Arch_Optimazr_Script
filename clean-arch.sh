#!/bin/bash

# Colores (bonito y claro)
GREEN="\033[1;32m"
BLUE="\033[1;34m"
YELLOW="\033[1;33m"
RESET="\033[0m"

echo -e "${BLUE}=== ARCH LINUX CLEAN & OPTIMIZE SCRIPT ===${RESET}"

#######################################
# 1. Actualizar mirrors
#######################################
echo -e "${GREEN}[1/10] Actualizando mirrors...${RESET}"
sudo reflector --latest 20 --protocol https --sort rate --save /etc/pacman.d/mirrorlist 2>/dev/null

#######################################
# 2. Actualizar sistema
#######################################
echo -e "${GREEN}[2/10] Actualizando sistema...${RESET}"
sudo pacman -Syu --noconfirm

#######################################
# 3. Limpiar cache de pacman
#######################################
echo -e "${GREEN}[3/10] Limpiando cache de pacman...${RESET}"
sudo pacman -Scc --noconfirm

#######################################
# 4. Eliminar paquetes huérfanos
#######################################
echo -e "${GREEN}[4/10] Eliminando paquetes huérfanos...${RESET}"
orphans=$(pacman -Qdtq)
if [[ -n "$orphans" ]]; then
    sudo pacman -Rns --noconfirm $orphans
else
    echo "No hay paquetes huérfanos."
fi

#######################################
# 5. Limpiar logs del sistema
#######################################
echo -e "${GREEN}[5/10] Limpiando logs del sistema...${RESET}"
sudo journalctl --vacuum-size=50M

#######################################
# 6. Limpiar cache de usuario
#######################################
echo -e "${GREEN}[6/10] Limpiando cache de usuario...${RESET}"
rm -rf ~/.cache/* 2>/dev/null

#######################################
# 7. Limpiar thumbnails e iconos
#######################################
echo -e "${GREEN}[7/10] Limpiando thumbnails e iconos...${RESET}"
rm -rf ~/.cache/thumbnails/* 2>/dev/null
sudo gtk-update-icon-cache -f /usr/share/icons/* &>/dev/null

#######################################
# 8. Limpiar cache npm/pip si existen
#######################################
echo -e "${GREEN}[8/10] Limpiando npm/pip (si existen)...${RESET}"

[ -d ~/.npm ] && rm -rf ~/.npm
[ -d ~/.cache/pip ] && rm -rf ~/.cache/pip

#######################################
# 9. Optimizar base de datos pacman
#######################################
echo -e "${GREEN}[9/10] Optimizando base de datos pacman...${RESET}"
sudo pacman-optimize 2>/dev/null
sudo rm -f /var/lib/pacman/db.lck

#######################################
# 10. Limpiar locales no usados
#######################################
echo -e "${GREEN}[10/10] Limpiando locales no usados...${RESET}"

sudo localedef --list-archive | grep -v "en_US.utf8" | xargs sudo localedef --delete-from-archive
sudo mv /usr/lib/locale/locale-archive /usr/lib/locale/locale-archive.tmpl
sudo build-locale-archive

#######################################
# Resumen final
#######################################
echo -e "${YELLOW}=== LIMPIEZA COMPLETA ===${RESET}"
df -h /
echo -e "${BLUE}Tu sistema está ultra optimizado. 🚀${RESET}"
