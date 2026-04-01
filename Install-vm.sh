# Créer le fichier du script
cat << 'EOF' > install-vm.sh
#!/bin/bash

echo -e "\033[31mPick your VM OS"
echo -e "\033[32m1\033[0m) \033[0;33mXubuntu 24.04\033[0m"
echo -e "\033[32m2\033[0m) \033[0;33mKubuntu 24.04\033[0m"
echo -e "\033[32m3\033[0m) \033[0;33mLubuntu 24.04\033[0m"
echo -e "\033[32m4\033[0m) \033[0;33mUbuntu 24.04\033[0m"
echo -e "\033[32m5\033[0m) \033[0;33mWindows 10 LTSC\033[0m"
echo -e "\033[32m6\033[0m) \033[0;33mWindows 11 LTSC\033[0m"
echo -e "\033[32m7\033[0m) \033[0;33mTiny11\033[0m"

read -p 'OS Number: ' num

if [ "$num" = "1" ]; then
    url="https://nl.archive.ubuntu.com/ubuntu-cdimage-xubuntu/releases/24.04/release/xubuntu-24.04-desktop-amd64.iso"
elif [ "$num" = "2" ]; then
    url="https://cdimage.ubuntu.com/kubuntu/releases/24.04/release/kubuntu-24.04-desktop-amd64.iso"
elif [ "$num" = "3" ]; then
    url="https://cdimage.ubuntu.com/lubuntu/releases/24.04/release/lubuntu-24.04-desktop-amd64.iso"
elif [ "$num" = "4" ]; then
    url="https://releases.ubuntu.com/noble/ubuntu-24.04-desktop-amd64.iso"
elif [ "$num" = "5" ]; then
    url="https://go.microsoft.com/fwlink/p/?LinkID=2195404&clcid=0x409&culture=en-us&country=US"
elif [ "$num" = "6" ]; then
    url="https://archive.org/download/26100-ltsc-x64-enus/26100.1.240331-1435.ge_release_CLIENT_ENTERPRISES_OEM_x64FRE_en-us.iso"
elif [ "$num" = "7" ]; then
    url="https://archive.org/download/tiny11-2311/tiny11%202311%20x64.iso"
else
    echo 'Invalid number.'
    exit 1
fi

read -p 'Cores to use in VM: ' cores
read -p 'RAM to use in VM (ex: 4G): ' ram
read -p 'VM disk size (ex: 30G): ' disk

echo -e "\033[33mMise à jour du système et installation de QEMU...\033[0m"
sudo apt update
sudo apt install qemu-kvm qemu-utils git wget -y

echo -e "\033[33mTéléchargement de l'ISO...\033[0m"
wget -O vm.iso "$url"

echo -e "\033[33mCréation du disque virtuel...\033[0m"
qemu-img create -f qcow2 vm.img "$disk"   # J'ai changé en qcow2 (mieux que raw)

echo -e "\033[33mTéléchargement de noVNC...\033[0m"
git clone https://github.com/novnc/noVNC.git --depth 1

# Création du script de lancement (version corrigée et améliorée)
cat << 'LAUNCH' > vm.sh
#!/bin/bash
echo -e "\033[32mDémarrage de la VM avec noVNC...\033[0m"
echo -e "\033[33m→ Accède à la VM dans ton navigateur : http://localhost:6080/vnc.html\033[0m"

sudo qemu-system-x86_64 \
  -m "$ram" \
  -smp "$cores" \
  -cpu host \
  -accel kvm \
  -boot order=dc \
  -drive file=vm.iso,media=cdrom,index=0 \
  -drive file=vm.img,format=qcow2,index=1 \
  -device virtio-net-pci,netdev=n0 \
  -netdev user,id=n0,hostfwd=tcp::5555-:22 \
  -device virtio-tablet \
  -device virtio-keyboard \
  -vga virtio \
  -display vnc=:0 \
  -daemonize

echo "VM démarrée en arrière-plan."
echo "Lancement du serveur noVNC..."
cd noVNC || exit
./utils/novnc_proxy --vnc localhost:5900
LAUNCH

chmod +x vm.sh

clear
echo -e '\033[0;32mInstallation terminée !\033[0m'
echo -e '\033[0;33mPour démarrer la VM, exécute :\033[0m \033[0;31m./vm.sh\033[0m'
echo -e '\033[33mUne fois lancé, ouvre ton navigateur sur : http://localhost:6080/vnc.html\033[0m'
EOF

# Rendre le script exécutable
chmod +x install-vm.sh

echo -e "\033[32mScript créé avec succès !\033[0m"
echo -e "\033[33mExécute maintenant :\033[0m \033[31m./install-vm.sh\033[0m"
