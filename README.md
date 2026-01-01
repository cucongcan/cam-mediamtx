# MediaMTX Docker

This project is designed to run [MediaMTX](https://github.com/bluenviron/mediamtx) (formerly rtsp-simple-server) using Docker. It is configured to record camera streams and store them on an external hard drive.

## Features

-   **Custom Build**: Uses a `Dockerfile` to create a custom `mediamtx` image.
-   **External Storage**: Recordings are saved to an external SSD, configured in `docker-compose.yml`.
-   **Multiple Protocols**: Supports RTSP, HLS, and WebRTC protocols.
-   **Security**: Uses internal authentication for users.

## Requirements

-   [Docker](https://docs.docker.com/get-docker/)
-   [Docker Compose](https://docs.docker.com/compose/install/)

## Setup

1.  **Clone the project:**
    ```sh
    git clone <your-repo-url>
    cd cam-mediamtx
    ```

2.  **Configure `mediamtx.yml`:**

    Open the `mediamtx.yml` file and modify the following information:
    -   **User password**: Replace `your-strong-password` in `authInternalUsers` with your strong password.
    -   **Camera paths**: In `paths`, update the IP addresses and authentication information for your cameras.

    ```yaml
    # mediamtx.yml

    # ... (other configurations)

    authInternalUsers:
      - user: admin
        pass: your-strong-password # <-- CHANGE THIS PASSWORD

    # ...

    paths:
      cam69:
        source: rtsp://admin:YOUR-STRONG-PASSWD@192.168.0.169:554/h264_stream_2 # <-- UPDATE
        record: yes
        # ...
      camyi:
        source: rtsp://192.168.0.69:554/ch0_1.h264 # <-- UPDATE
        record: yes
        # ...
    ```

3.  **Configure `docker-compose.yml`:**

    Ensure that the volume path for recordings is correct. Change `/Volumes/SSD-1TB/recordings` if you want to store recordings in a different location.

    ```yaml
    # docker-compose.yml
    services:
      mediamtx:
        # ...
        volumes:
          - ./mediamtx.yml:/mediamtx.yml
          - /Volumes/SSD-1TB/recordings:/recordings # <-- CHANGE IF NECESSARY
    ```

## Usage

1.  **Start the server:**
    ```sh
    docker-compose up -d
    ```
    This command will build the Docker image (if not already built) and start the `mediamtx` container in the background.

2.  **Check logs:**
    ```sh
    docker-compose logs -f mediamtx
    ```

3.  **Access streams:**
    -   **RTSP**: `rtsp://<your-server-ip>:8554/<path_name>`
    -   **HLS**: `http://<your-server-ip>:8888/<path_name>.m3u8`
    -   **WebRTC**: `http://<your-server-ip>:8889/<path_name>`

    Examples:
    -   `rtsp://<your-server-ip>:8554/cam69`
    -   `http://<your-server-ip>:8888/camyi.m3u8`

## Access Web UI

MediaMTX has a built-in web interface. You can access it at `http://<your-server-ip>:8888`. From there, you can view active streams and other information.

## Proxy with Nginx Proxy Manager

If you want to access MediaMTX remotely and securely, you can use a reverse proxy like [Nginx Proxy Manager](https://nginxproxymanager.com/).

You will need to create a proxy host and point it to `mediamtx:8888` (for HLS and Web UI) or `mediamtx:8889` (for WebRTC).