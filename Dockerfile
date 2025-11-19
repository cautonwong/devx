# Dockerfile for the devx Polyglot Development Environment
#
# This Dockerfile uses a multi-stage build to create a modular and maintainable
# environment with all necessary tools and dependencies.

# --- Base Stage ---
# Contains the OS, common utilities, and Python, which are used by all other stages.
FROM ubuntu:22.04 AS base
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    make \
    gcc \
    g++ \
    wget \
    tar \
    cpio \
    unzip \
    rsync \
    file \
    bc \
    curl \
    python3 \
    python3-pip \
    python3-venv \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# --- Web Development Stage ---
# Contains tools for backend (Go, Node, Rust) and frontend development.
FROM base AS web_dev
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    nodejs \
    npm \
    golang-go \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Rust via rustup
ENV CARGO_HOME=/root/.cargo
ENV PATH="$CARGO_HOME/bin:$PATH"
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

# --- Embedded Development Stage ---
# Contains tools for BSP (Linux/RTOS) development.
FROM base AS embedded
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Python deps for Zephyr/etc.
    python3-dev \
    python3-setuptools \
    python3-wheel \
    python3-ply \
    python3-pyelftools \
    # Build system tools
    libssl-dev \
    cmake \
    ninja-build \
    device-tree-compiler \
    # BSP tools
    debootstrap \
    qemu-user-static \
    qemu-system-arm \
    gawk \
    diffstat \
    texinfo \
    chrpath \
    socat \
    genext2fs \
    # Database clients for linking
    libpq-dev \
    && apt-get clean && rm -rf /var/lib/apt/lists/*
# Install west
RUN pip3 install west

# --- Desktop Development Stage ---
# Contains tools for Qt and Flutter development.
FROM base AS desktop
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Qt dependencies
    qtbase5-dev \
    qtchooser \
    qt5-qmake \
    qtbase5-dev-tools \
    # Flutter dependencies
    openjdk-11-jdk \
    libglu1-mesa \
    libgdk-pixbuf2.0-dev \
    libgtk-3-dev \
    liblzma-dev \
    libstdc++6 \
    libpng-dev \
    libjpeg-dev \
    libfontconfig1 \
    libx11-dev \
    libgl1-mesa-glx \
    xvfb \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Flutter SDK
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="$FLUTTER_HOME/bin:$PATH"
ARG FLUTTER_VERSION
ARG FLUTTER_TARBALL=flutter_linux_${FLUTTER_VERSION}-stable.tar.xz
COPY downloads/${FLUTTER_TARBALL} /tmp/
RUN mkdir -p ${FLUTTER_HOME} && \
    tar -xf /tmp/${FLUTTER_TARBALL} -C /opt/ && \
    rm /tmp/${FLUTTER_TARBALL} && \
    flutter precache && \
    flutter doctor

# --- Final Devcontainer Stage ---
# Combines all tools from the previous stages into a single environment.
FROM base AS final
ENV DEBIAN_FRONTEND=noninteractive

# Copy tools from other stages
COPY --from=web_dev /usr/bin/node /usr/bin/
COPY --from=web_dev /usr/bin/npm /usr/bin/
COPY --from=web_dev /usr/lib/go-* /usr/lib/
COPY --from=web_dev /usr/bin/go* /usr/bin/
COPY --from=web_dev /root/.cargo /root/.cargo
COPY --from=embedded / /
COPY --from=desktop / /

# Set environment variables
ENV CARGO_HOME=/root/.cargo
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="$CARGO_HOME/bin:$FLUTTER_HOME/bin:$PATH"

# Set the working directory
WORKDIR /workspaces/devx

# Set a default command to keep the container running
CMD ["sleep", "infinity"]
