# MediaMTX Docker

Dự án này dùng để chạy [MediaMTX](https://github.com/bluenviron/mediamtx) (trước đây là rtsp-simple-server) bằng Docker. Nó được cấu hình để ghi lại các luồng (stream) từ camera và lưu trữ chúng vào ổ cứng ngoài.

## Các tính năng

- **Build tùy chỉnh**: Sử dụng `Dockerfile` để tạo một image `mediamtx` tùy chỉnh.
- **Lưu trữ ngoài**: Các bản ghi được lưu vào một ổ SSD ngoài, được cấu hình trong `docker-compose.yml`.
- **Nhiều giao thức**: Hỗ trợ các giao thức RTSP, HLS và WebRTC.
- **Bảo mật**: Sử dụng xác thực nội bộ cho người dùng.

## Yêu cầu

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/)

## Cài đặt

1.  **Clone dự án:**
    ```sh
    git clone <your-repo-url>
    cd cam-mediamtx
    ```

2.  **Cấu hình `mediamtx.yml`:**

    Mở file `mediamtx.yml` và chỉnh sửa các thông tin sau:
    - **Mật khẩu người dùng**: Thay `your-strong-password` trong `authInternalUsers` bằng một mật khẩu mạnh của bạn.
    - **Đường dẫn camera**: Trong `paths`, cập nhật địa chỉ IP và thông tin xác thực cho các camera của bạn.

    ```yaml
    # mediamtx.yml

    # ... (các cấu hình khác)

    authInternalUsers:
      - user: admin
        pass: your-strong-password # <-- THAY ĐỔI MẬT KHẨU NÀY

    # ...

    paths:
      cam69:
        source: rtsp://admin:YOUR-STRONG-PASSWD@192.168.0.169:554/h264_stream_2 # <-- CẬP NHẬT
        record: yes
        # ...
      camyi:
        source: rtsp://192.168.0.69:554/ch0_1.h264 # <-- CẬP NHẬT
        record: yes
        # ...
    ```

3.  **Cấu hình `docker-compose.yml`:**

    Đảm bảo rằng đường dẫn volume cho bản ghi là chính xác. Thay đổi `/Volumes/SSD-1TB/recordings` nếu bạn muốn lưu các bản ghi ở một nơi khác.

    ```yaml
    # docker-compose.yml
    services:
      mediamtx:
        # ...
        volumes:
          - ./mediamtx.yml:/mediamtx.yml
          - /Volumes/SSD-1TB/recordings:/recordings # <-- THAY ĐỔI NẾU CẦN
    ```

## Sử dụng

1.  **Khởi động server:**
    ```sh
    docker-compose up -d
    ```
    Lệnh này sẽ build Docker image (nếu chưa có) và khởi động container `mediamtx` ở chế độ nền.

2.  **Kiểm tra logs:**
    ```sh
    docker-compose logs -f mediamtx
    ```

3.  **Truy cập các luồng (stream):**
    - **RTSP**: `rtsp://<your-server-ip>:8554/<path_name>`
    - **HLS**: `http://<your-server-ip>:8888/<path_name>.m3u8`
    - **WebRTC**: `http://<your-server-ip>:8889/<path_name>`

    Ví dụ:
    - `rtsp://<your-server-ip>:8554/cam69`
    - `http://<your-server-ip>:8888/camyi.m3u8`

## Truy cập Web UI

MediaMTX có một giao diện web tích hợp. Bạn có thể truy cập nó tại `http://<your-server-ip>:8888`. Từ đó, bạn có thể xem các luồng đang hoạt động và các thông tin khác.

## Proxy với Nginx Proxy Manager

Nếu bạn muốn truy cập MediaMTX từ xa một cách an toàn, bạn có thể sử dụng một reverse proxy như [Nginx Proxy Manager](https://nginxproxymanager.com/).

Bạn cần tạo một proxy host và trỏ nó đến `mediamtx:8888` (cho HLS và Web UI) hoặc `mediamtx:8889` (cho WebRTC).