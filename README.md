# The `devx` Polyglot Development Environment

Welcome to `devx`, a comprehensive, containerized development environment designed to streamline development across a wide variety of technology stacks.

This repository is a "monorepo" containing several "boilerplate" projects, each pre-configured to work out-of-the-box within the provided Docker development container.

## Core Philosophy

-   **Unified Environment**: A single, consistent, and reproducible development environment for all projects, powered by Docker and VS Code. No more "it works on my machine."
-   **Best Practices**: Each boilerplate is structured to follow industry best practices for that specific technology.
-   **Rapid Prototyping**: Quickly start new projects in embedded systems, backend, frontend, and more, without the usual setup overhead.
-   **Extensibility**: The structure is designed to be easily extended with new boilerplates or examples.

## What's Inside? - The Boilerplates

This repository contains the following boilerplate projects:

-   `linux/`: For building custom embedded Linux systems using Buildroot. Includes examples for QEMU, Raspberry Pi, and Orange Pi.
-   `rtos/`: For developing with Real-Time Operating Systems like FreeRTOS and Zephyr.
-   `backend/`: A multi-language backend environment with examples in Go, Node.js, Python, and Rust, all with hot-reloading and database integration.
-   `frontend/`: A React-based frontend boilerplate ready to connect to the backend services.
-   `database/`: Examples and scripts for interacting with PostgreSQL, MongoDB, and SQLite.
-   `qt/`: A boilerplate for creating desktop applications with Qt and QML.
-   `flutter/`: A boilerplate for building cross-platform mobile, web, and desktop applications with Flutter.

## The "One-Click" Development Environment

The heart of this project is the unified development environment. It uses VS Code and Docker to provide a pre-configured Linux environment with all the necessary SDKs, toolchains, and dependencies for every single boilerplate in this repository.

### Prerequisites

1.  [Docker Desktop](https://www.docker.com/products/docker-desktop) (for Windows/Mac) or Docker Engine (for Linux).
2.  [Visual Studio Code](https://code.visualstudio.com/).
3.  The [VS Code Remote - Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers).

### How to Start (The "Dummy-Proof" Guide)

1.  **Clone this repository.**
2.  **Open the `devx` folder in VS Code.**
3.  **Wait for the pop-up:** In the bottom-right corner, you will see a notification that says:
    > "Folder contains a Dev Container configuration file. Reopen folder to develop in a container."
4.  **Click the "Reopen in Container" button.**

**What happens now?**
-   VS Code will now build the Docker image defined in the `Dockerfile`. This will take a **long time** on the first run (potentially 30-60 minutes or more) as it downloads and installs SDKs for all the different technologies.
-   Once built, the container will start, and VS Code will automatically connect to it.
-   Your VS Code window is now a client for a fully-configured Linux development machine. The terminal (`Ctrl+`` ` ``) is a Linux terminal, and all files are accessible.

### How to Stop

-   Simply close VS Code.
-   To restart the environment, just reopen the folder in VS Code and click "Reopen in Container" again. The second start will be much faster as the Docker image is already built.

## Next Steps

Once you are inside the devcontainer, you can start exploring the individual boilerplates. Each boilerplate directory has its own detailed `README.md` with instructions on how to get started.

For example, to start with the Linux BSP development:
```sh
cd linux
```
Then, open the `README.md` in that directory and follow the instructions.

意图
1. 多个boilerplate 直接可以在docker desktop for windows中构建别的应用
2. 对外部的依赖 统一下载到downloads目录下 不存在才下载  避免重复下载
3. 根目录下的makefile 支撑CI/CD

1. bsp_rtos 重命名为rtos
2. bsp-linux 重命名为linux


1. 再次完整梳理devx 看看每个sub boilerplate还缺什么 还不够完善的  哪些不够符合最佳实践
2. 哪些灵活性不够 出现了硬编码的情况
3. 要能够直接可执行


假设我现在要构建一个orange pi 5 plus的镜像  能直接再此make吗

Schema 管理/数据库迁移

https://github.com/cautonwong/devx