# Run Windows 11 in a VM with Asahi

Credits on: https://discussion.fedoraproject.org/u/aykevl

Helper repository to quickly start up a windows 11 vm in an arm linux host.

- Download win-arm.iso from https://www.microsoft.com/en-us/evalcenter/download-windows-11-iot-enterprise-ltsc-eval
- Download virt-win.iso from https://github.com/virtio-win/virtio-win-pkg-scripts/blob/master/README.md

---

- First time you run the script, it install the system and it is rebooted
  several times.
- The other times, no driver devices ISO is attached, nor the installation media
  and just run the installed VM.

> I found situation to run with graphics hardware acceleration in an Arch linux
> distribution.

## References

- [Tutorial: how to create a Window 11 VM](https://discussion.fedoraproject.org/t/tutorial-how-to-create-a-windows-11-vm/147506).
- [virtio-win](https://github.com/virtio-win/virtio-win-pkg-scripts/blob/master/README.md).

