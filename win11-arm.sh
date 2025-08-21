#!/bin/sh

performance_cores=$(awk '
  /^processor/ { proc=$3 } 
  /^CPU part/ {
    if ($4 == "0x023" || $4 == "0x025" || $4 == "0x029" || $4 == "0x033" || $4 == "0x035" || $4 == "0x039")
      procs=procs ? procs","proc : proc
  } END { print procs }
' /proc/cpuinfo)

QEMU_EFI_FD_PATH="/usr/share/edk2/aarch64/QEMU_EFI.fd"
QEMU_DISK="win11.qcow2"

install_win11() {
  local _filename

  # I am happy to see youu!
  _filename="windows-11-iot.iso"
  if [ ! -e "${_filename}" ]; then
    printf "error: I cannot find '%s' file\n" "${_filename}"
    printf "info: download and rename to this folder as '%s' from '%s'\n" "${_filenama}" "https://www.microsoft.com/en-us/evalcenter/download-windows-11-iot-enterprise-ltsc-eval" >&2
    return 1
  fi

  # I am happy to see you too!
  _filename="virtio-win.iso"
  if [ ! -e "${_filename}" ]; then
    printf "error: I cannot find '%s' file\n" "${_filename}" >&2
    printf "info: download from '%s'\n" "https://github.com/virtio-win/virtio-win-pkg-scripts/blob/master/README.md" >&2
    printf "info: rename the file to this folder as '%s'\n" "${_filename}" >&2
    return 1
  fi

  _filename="${QEMU_DISK}"
  if [ ! -e "${_filename}" ]; then
    qemu-img create -f qcow2 "${_filename}" 25G
  fi

  if [ ! -e "${QEMU_EFI_FD_PATH}" ]; then
    printf "error: bios file '%s' is required\n" "${QEMU_EFI_FD_PATH}" >&2
    return 1
  fi

  taskset -c "$performance_cores" \
    qemu-system-aarch64 \
      -display sdl,gl=off \
      -cpu host \
      -M virt \
      -enable-kvm \
      -m 4G \
      -smp 2 \
      -bios "${QEMU_EFI_FD_PATH}" \
      -hda "${QEMU_DISK}" \
      -device qemu-xhci \
      -device ramfb \
      -device usb-storage,drive=install \
      -drive if=none,id=install,format=raw,media=cdrom,file=windows-11-iot.iso \
      -device usb-storage,drive=virtio-drivers \
      -drive if=none,id=virtio-drivers,format=raw,media=cdrom,file=virtio-win.iso \
      -object rng-random,filename=/dev/urandom,id=rng0 \
      -device virtio-rng-pci,rng=rng0 \
      -audio driver=pipewire,model=virtio \
      -device usb-kbd \
      -device usb-tablet \
      -nic user,model=virtio-net-pci
}

start_win11() {
  # https://www.qemu.org/docs/master/system/devices/virtio-gpu.html
  taskset -c "$performance_cores" \
    qemu-system-aarch64 \
      -display sdl,gl=on \
      -cpu host \
      -M virt \
      -enable-kvm \
      -m 4G \
      -smp 2 \
      -bios "${QEMU_EFI_FD_PATH}" \
      -hda "${QEMU_DISK}" \
      -device qemu-xhci \
      \
      -display spice-app,gl=on \
      \
      -device usb-storage,drive=virtio-drivers \
      -drive if=none,id=virtio-drivers,format=raw,media=cdrom,file=virtio-win.iso \
      -object rng-random,filename=/dev/urandom,id=rng0 \
      -device virtio-rng-pci,rng=rng0 \
      -audio driver=pipewire,model=virtio \
      -device usb-kbd \
      -device usb-tablet \
      -nic user,model=virtio-net-pci
}

##
# Entry point
##
main() {
  if [ ! -e "${QEMU_DISK}" ]; then
    install_win11
  else
    start_win11
  fi
}

if [ "$(which "${BASH_SOURCE[0]}")" == "$(which "$0")" ]; then
    main "$@"
    exit $?
fi

