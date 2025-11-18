# Flutter Boilerplate

Welcome to the Flutter Boilerplate!

This directory is your launchpad for building beautiful, natively compiled applications for mobile, web, and desktop from a single codebase.

## Core Philosophy

-   **Single Codebase, Multiple Platforms**: Write your code once in the Dart language and compile it for Android, iOS, Linux, Windows, macOS, and the Web.
-   **Expressive UI**: Flutter's widget-based architecture and rich motion APIs allow you to build beautiful, custom user interfaces quickly.
-   **Native Performance**: Flutter code is compiled to ARM or Intel machine code as well as JavaScript, ensuring you get native performance on any device.

## The Devcontainer Environment

Our devcontainer comes with the full Flutter SDK pre-installed. This means you can build and run Flutter apps for Web and Linux Desktop targets right out of the box.

**Note on Mobile Development**: Building for Android and iOS requires their respective SDKs (the Android SDK and Xcode). While these are not included in the devcontainer to keep its size manageable, you can install them or use a separate machine for mobile builds.

## Included Examples

-   `01-counter-app/`: The classic Flutter "Hello World" counter application.
-   `02-state-management/`: A counter app that uses the `Provider` package, a simple and popular way to manage application state.
-   `03-api-integration/`: A more advanced example that fetches data from a public REST API and displays it in a list.

## Getting Started: A "Dummy-Proof" Guide

Let's build and run the API integration example for the **Web**.

1.  **Make sure you are in the devcontainer.**

2.  **Navigate to the example directory:**
    ```sh
    cd flutter/03-api-integration
    ```

3.  **Get the Flutter packages (dependencies):**
    ```sh
    flutter pub get
    ```
    **Expected Output:**
    ```
    Resolving dependencies...
    Got dependencies!
    ```

4.  **Check your devices:** Let's see what targets Flutter can see.
    ```sh
    flutter devices
    ```
    **Expected Output:** You should see at least `Linux (desktop)` and `Chrome (web)`.
    ```
    2 connected devices:
    Linux (desktop) • linux  • linux-x64  • Ubuntu 22.04.3 LTS
    Chrome (web)    • chrome • web-javascript • Google Chrome
    ```

5.  **Run the app on the Web:** This command will compile the app and start a web server.
    ```sh
    flutter run -d chrome
    ```

6.  **See the output:**
    ```
    Launching lib/main.dart on Chrome in debug mode...
    Waiting for connection from debug service on Chrome...
    ```
    A new Chrome window will not automatically open. However, VS Code's port forwarding will make the web server accessible.

7.  **Open the application:** Open your local web browser and navigate to the URL shown in the terminal (it will be something like `http://localhost:12345`). You should see the application running, displaying a list of posts fetched from the internet.

### Running for Linux Desktop

Running for the Linux desktop target is more complex due to the GUI-in-Docker challenge mentioned in the `qt/README.md`. While you can build the app (`flutter build linux`), running it requires an X11 server connection to your host. The web target is the easiest way to see your app visually from the devcontainer.
