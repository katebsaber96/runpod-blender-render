# A slim RunPod image for headless Blender rendering: Blender, its system libraries, the Vulkan and EGL
# loaders EEVEE uses to reach the NVIDIA GPU without a display, and an SSH server that trusts the
# PUBLIC_KEY RunPod passes in.
FROM ubuntu:22.04

ARG BLENDER_URL=https://download.blender.org/release/Blender5.3/blender-5.3.0-linux-x64.tar.xz

ENV DEBIAN_FRONTEND=noninteractive \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=all

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl xz-utils openssh-server \
        libegl1 libgl1 libglu1-mesa libglvnd0 libvulkan1 libxkbcommon0 libxi6 libxrender1 libsm6 \
        libxxf86vm1 libxfixes3 libx11-6 libxext6 libxrandr2 libxinerama1 libxcursor1 \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/blender \
    && curl -sSL "$BLENDER_URL" | tar xJ -C /opt/blender --strip-components=1 \
    && ln -s /opt/blender/blender /usr/local/bin/blender

RUN mkdir -p /usr/share/glvnd/egl_vendor.d \
    && printf '{"file_format_version":"1.0.0","ICD":{"library_path":"libEGL_nvidia.so.0"}}\n' \
        > /usr/share/glvnd/egl_vendor.d/10_nvidia.json \
    && mkdir -p /etc/vulkan/icd.d \
    && printf '{"file_format_version":"1.0.0","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.3"}}\n' \
        > /etc/vulkan/icd.d/nvidia_icd.json \
    && mkdir -p /run/sshd /workspace

COPY start.sh /start.sh
RUN chmod +x /start.sh

WORKDIR /workspace
CMD ["/start.sh"]
