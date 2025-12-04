# xrt-npu-opt-rpms

RPMs to use the XDNA NPU on Fedora. Includes:
- XRT for NPU in both rpm and tar.gz
- pyxrt in .so for python versions 3.10 to 3.14(all inclusive)
- XRT XDNA plugin with and without the kernel driver/ kmod in rpm

TODO: Make spec files to build and distribute via COPR.

This was built by using the build.sh file

Note: The pyxrt builds seem to rebuild multiple core_common_ something files and also rebuild libxrt_coreutil before building the .so so the pyxrt 3.10 to 3.13 might be linked against slightly different binaries of libxrt_coreutil than the installed XRT. Hopefully this isnt the case and/or we dont get issues from this. pyxrt built against 3.14 shouldnt have these issues as it was built during the main XRT build though mlir-aie quick setup script checks for python 3.10 or 3.12

Some other notes:
- If xrt-smi fails on fedora check memlock limit I set mine to unlimited and xrt-smi worked
- If you try to use this in docker make sure the sebool container_use_devices is true
- Make sure to do ``` source /opt/xilinx/xrt/setup.sh ``` or setup.csh if you use csh
- If import pyxrt fails make sure you have the .so of the correct python version in /opt/xilinx/xrt/python and have sourced setup.sh/setup.csh to set the correct PYTHONPATH
 
Build deps
```
sudo dnf install -y git openssl jq wget python3.12 gcc-c++ cmake \
rpm-build curl-devel boost-devel rapidjson-devel libdrm-devel \
ocl-icd-devel ncurses-devel protobuf-devel python3.12-devel gtest-devel \
libuuid-devel systemtap-sdt-devel libstdc++-static \
glibc-static python3-pybind11 dkms kernel-headers kernel-devel-matched
```
Note: ocl-icd conflicted with OpenCL-ICD-Loader as of a few months before writing this article. I had install ocl-icd-devel with dnf --allowerasing and havent had issues on my system by doing so

