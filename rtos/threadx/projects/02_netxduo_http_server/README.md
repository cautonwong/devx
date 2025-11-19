# NetX Duo HTTP Server Example

This example demonstrates a simple web server running on ThreadX using the NetX Duo TCP/IP stack.

## Description

The application initializes the ThreadX kernel and the NetX Duo system. It creates a single IP instance that uses a simulated RAM-based network driver. This driver allows the application to run in a self-contained manner without any physical network hardware, making it ideal for QEMU.

An HTTP server is created and started. The server listens on port 80 at the IP address `192.168.1.10`. When it receives a request, a callback function is invoked, which sends back a simple hardcoded HTML page: `<html><body><h1>Hello, World!</h1></body></html>`.

## How to Build

First, update `rtos/threadx/threadx.config` to select this project:
```
PROJECT=02_netxduo_http_server
```

Then, from the `rtos/threadx` directory, run:

```sh
make build
```

This will compile all the necessary ThreadX and NetX Duo source files along with the application and link them into a final executable: `build/app.elf`.

## How to Run

This example is configured to run in QEMU. From the `rtos/threadx` directory, run:

```sh
make qemu
```

### Network Simulation Notes

The default QEMU command for the `mps2-an385` machine does **not** include network simulation. While the application will run and the HTTP server will start, you will not be able to connect to it from the host machine.

To perform a full network simulation, you would need a more advanced QEMU setup involving `tuntap` devices to bridge QEMU's virtual network with the host's network. This is beyond the scope of this simple boilerplate. The primary purpose of this example is to provide a compilable and runnable starting point for a NetX Duo application.
