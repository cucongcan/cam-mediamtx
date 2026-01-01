
FROM bluenviron/mediamtx:latest AS mediamtx


FROM alpine:latest


RUN apk add --no-cache tzdata


COPY --from=mediamtx /mediamtx /
COPY --from=mediamtx /mediamtx.yml /


ENV TZ=Asia/Ho_Chi_Minh


ENTRYPOINT [ "/mediamtx" ]