# Qt / QML Boilerplate

Welcome to the Qt Boilerplate!

This directory provides a starting point for building cross-platform desktop applications using the powerful Qt framework. The examples focus on using QML, Qt's declarative language for creating fluid and modern user interfaces.

## Core Philosophy

-   **Declarative UI**: QML allows you to design user interfaces in a way that is similar to web technologies like CSS and JavaScript, making it fast and intuitive.
-   **C++ Integration**: Demonstrates how to seamlessly integrate a QML frontend with a powerful C++ backend, allowing you to separate UI logic from application logic.
-   **Standard Build System**: All examples use [CMake](https://cmake.org/), the industry standard for building C++ applications, making them portable and easy to understand.

## The Challenge: GUI Apps in Docker

Running a graphical user interface (GUI) application from inside a Docker container is complex. The container itself has no screen. To see the application, you need to "forward" the display from the container to your local machine.

This requires connecting the container to your host machine's X11 server (on Linux) or an X11 server application (like Xming or VcXsrv on Windows). This setup is highly system-dependent and beyond the scope of this boilerplate.

**Therefore, the recommended workflow is:**

1.  **Build inside the container**: Use the devcontainer to compile your Qt application. This ensures you have the correct libraries and a consistent build environment.
2.  **Run on your local machine**: Copy the compiled executable from the container to your local machine (which has a desktop environment) and run it there.

## Included Examples

-   `01-counter-app/`: A very simple counter app, built entirely in QML.
-   `02-signals-slots/`: Demonstrates the core of Qt's power: connecting signals (like a button click in QML) to slots (functions in C++).
-   `03-list-view/`: Shows how to use a C++ model to provide data to a `ListView` in QML, a fundamental pattern for any data-driven application.

## Getting Started: A "Dummy-Proof" Guide

Let's build the "signals and slots" example.

1.  **Make sure you are in the devcontainer.**

2.  **Navigate to the example directory:**
    ```sh
    cd qt/02-signals-slots
    ```

3.  **Create a build directory:** It's good practice to build "out-of-source" to keep the source directory clean.
    ```sh
    mkdir build
    cd build
    ```

4.  **Run CMake to configure the project:** This command finds the Qt libraries and generates the `Makefile`.
    ```sh
    cmake ..
    ```
    **Expected Output:**
    ```
    -- The CXX compiler identification is GNU 11.4.0
    -- Check for working CXX compiler: /usr/bin/c++
    ...
    -- Configuring done
    -- Generating done
    -- Build files have been written to: /workspaces/devx/qt/02-signals-slots/build
    ```

5.  **Run Make to compile the application:**
    ```sh
    make
    ```
    **Expected Output:**
    ```
    [ 12%] Automatic MOC for target signals-slots
    ...
    [100%] Linking CXX executable signals-slots
    [100%] Built target signals-slots
    ```
    You now have an executable file named `signals-slots` inside the `build` directory.

6.  **Running the application:** As mentioned above, you cannot easily run this GUI application inside the container. You would need to copy the `signals-slots` executable to your host machine's desktop and run it there (assuming you have the Qt5 libraries installed on your host).
