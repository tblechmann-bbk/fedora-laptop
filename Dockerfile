FROM quay.io/fedora-ostree-desktops/xfce-atomic:45

# Single RUN = single layer. ./build is bind-mounted only for this step,
# so neither the script nor the source files end up in the image.
RUN --mount=type=bind,source=build,target=/ctx \
    bash /ctx/build.sh
