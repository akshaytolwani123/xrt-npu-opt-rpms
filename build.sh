mkdir packages/
mkdir packages/xrt/
mkdir packages/xrt/python
mkdir packages/xdna-driver/
mkdir packages/xdna-driver/kmod
mkdir packages/xdna-driver/nokmod

git clone https://github.com/amd/xdna-driver.git
cd xdna-driver
git submodule update --init --recursive

tmpdir=$(mktemp -d)
ln -s "$(command -v cmake)" "$tmpdir/cmake3"

export PATH="$tmpdir:$PATH"

cd xrt/build/
./build.sh -npu -opt

cd Release/

for pyver in 3.10 3.11 3.12 3.13; do
    # IMPORTANT: Delete CmakeCache.txt
    # If you dont alternate builds will fail like 3.10 and 3.12 will fail
    # but 3.11 and 3.13 will work.
    # Sucks to debug
    rm -f CMakeCache.txt
    python${pyver} -m venv venv_${pyver}
    source venv_${pyver}/bin/activate
    pip install pybind11
    sleep 1
    cmake -DXRT_NPU=1 -DXRT_ENABLE_WERROR=1 -DCMAKE_INSTALL_PREFIX=/opt/xilinx/xrt -DCMAKE_BUILD_TYPE=Release ../../src
    cmake --build . --target pyxrt --parallel $(nproc)
    deactivate
    rm -rf venv_${pyver}
done

cp *.rpm ../../../../packages/xrt/
cp *.tar.gz ../../../../packages/xrt/
cp python/pybind11/*.so ../../../../packages/xrt/python/

cd ../../../build/
./build.sh -release
cp Release/*.rpm ../../packages/xdna-driver/kmod/

./build.sh -release -nokmod
for rpm in Release/*.rpm; do
    cp "$rpm" "../../packages/xdna-driver/nokmod/$(basename "$rpm" .rpm)-nokmod.rpm"
done

rm -rf "$tmpdir"
