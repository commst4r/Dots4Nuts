# Void linux installation with btrfs and septare home partition

### Linux partitions:
/dev/sda1 <- efi partition 500M
/dev/sda2 <- main partition
/dev/sda3 <- home partition

## 1. Format the Partitions
```
# cfdisk  /dev/sda

# mkfs.vfat /dev/sda1

# mkfs.btrfs /dev/{sda2,sda3}
```
## 2. Setup btrfs for root partition 
```
# BTRFS_OPTS="rw,noatime,ssd,compress-force=lzo,space_cache=v2,discard=async,defaults"

# mount -o $BTRFS_OPTS /dev/sda2 /mnt

# btrfs subvolume create /mnt/@

# btrfs subvolume create /mnt/@snapshots

# btrfs subvolume create /mnt/@var_log

# btrfs subvolume create /mnt/@var_cache

# umount /mnt
```
## 3. Setup btrfs for home partition 
 ``` 
# mount -o $BTRFS_OPTS /dev/sda3 /mnt 

# btrfs subvolume create /mnt/@home 

# umount /mnt 
```
## 4. Mount everything for installation
### 1. Mount Root
`# mount -o $BTRFS_OPTS,subvol=@ /dev/sda2 /mnt`
### 2.  Create Directorys
`# mkdir -p /mnt/{boot/efi,home,.snapshots,var/log,var/cache}`
### 3. Mount everything else 
```
# mount -o $BTRFS_OPTS,subvol=@snapshots /dev/sda2 /mnt/.snapshots
#
# mount -o $BTRFS_OPTS,subvol=@var_log /dev/sda2 /mnt/var/log
#
# mount -o $BTRFS_OPTS,subvol=var_cache /dev/sda2 /mnt/var/cache
```
### 4. Mount Home
`# mount -o $BTRFS_OPTS,subvol=@home /dev/sda3 /mnt/home`

### 5. Mount Boot 
`# mount /dev/sda1 /mnt/boot/efi`


## 5. Install the System

```
# REPO=https://repo-fastly.voidlinux.org/
# ARCH=x86_64

# XBPS_ARCH=$ARCH xbps-install -Sy -r /mnt -R "$REPO" base-system git neovim btrfs-progs NetworkManager grub-x86_64-efi efibootmgr fish-shell bluetui bluez elogind dbus blueman pipewire wireblumber alsa-pipewire wireplumber-elogind pavucontrol openssh snapper btop fastfetch zoxide ncdu lsd kitty
```
## 6. Generate the filesystem table
`# xgenfstab -U /mnt > /mnt/etc/fstab`

## 7. Chroot to the system 
`# xchroot /mnt bash`

## 8. Setup the timezone
```
# ln -s /usr/share/zoneinfo/YourRegion/Your_Timezone /etc/localtime
# hwclock --systohc
```

## 9. Set your hostname
`# echo "void" > /etc/hostname`

## 10. Set your password and create the user
```
passwd
useradd -G wheel,audio,video -d /home/comst4r -M -s /bin/fish comst4r
passwd comst4r
```

## 11. Install grub 
```
# grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=grub
#grub-mkconfig -o /boot/grub/grub.cfg
```

## Extras
To set x.org's keyboard layout with Arabic layout and swap escape with capslock , go to `nvim /etc/X11/xorg.conf.d/00-keyboard.conf` and paste the following in there:
`Section "InputClass"
        Identifier "system-keyboard"
        MatchIsKeyboard "on"
        Option "XkbLayout" "us,ara"
        Option "XkbOptions" "grp:ctrl_space_toggle,caps:swapescape"
EndSection`
Also `nvim 99-touchpad.conf` and add 
`Section "InputClass"
    Identifier "touchpad"
    MatchDriver "libinput"
    MatchIsTouchpad "on"
    Option "Tapping" "on"                
    Option "NaturalScrolling" "true"     
    Option "DisableWhileTyping" "true"   
    Option "TapButton1" "1"              
    Option "TapButton2" "3"              
    Option "TapButton3" "2"              
    Option "HorizontalScrolling" "true"  
    Option "Sensitivity" "1"          
EndSection`



