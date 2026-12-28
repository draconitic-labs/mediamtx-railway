# MediaMTX on Railway

Your own live video server. Send a stream from OBS, ffmpeg or a camera encoder, and people watch it on a web page.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/m-RHJ6?referralCode=x2gY4d&utm_medium=integration&utm_source=template&utm_campaign=mediamtx)

The button is our referral link: a new Railway account opened through it gets $20 in credit, and Railway pays us a share of what that account spends. [The same template without the referral](https://railway.com/deploy/m-RHJ6).

[MediaMTX](https://github.com/bluenviron/mediamtx) does the streaming. This repository adds what it needs to run on Railway: a password for sending video, a player page, one public address for everything, a health check, and recording to a volume.

## Send video from OBS

Open the service's **Variables** tab in Railway. In OBS go to Settings, Stream, and choose the Custom service.

| OBS field | Copy from |
| --- | --- |
| Server | `OBS_SERVER` |
| Stream key | `OBS_STREAM_KEY` |

Use the x264, NVENC, QuickSync or Apple H.264 encoder with a keyframe interval of 2 seconds. Start streaming, then open your Railway domain.

With ffmpeg:

```sh
ffmpeg -re -i video.mp4 -c:v libx264 -g 60 -pix_fmt yuv420p -c:a aac -f flv "$OBS_SERVER/$OBS_STREAM_KEY"
```

## Watch

- `https://your-domain/` plays the stream called `live`.
- `https://your-domain/?s=stage2` plays another one. To send it, change `live` in the stream key to `stage2`.
- `https://your-domain/live/index.m3u8` is the HLS address for VLC, a phone app or your own site.

## Settings

| Variable | Default | What it does |
| --- | --- | --- |
| `PUBLISH_PASSWORD` | generated | Needed to send video. The user name is `publisher`. |
| `VIEW_PASSWORD` | empty | Set it to make viewers sign in as `viewer` with this password. Empty means anyone with the link can watch. |
| `RECORD` | `no` | `yes` saves every stream to the volume. |
| `KEEP_RECORDINGS_FOR` | `24h` | Older recordings are deleted. |

Any other [MediaMTX setting](https://mediamtx.org/docs/usage/configuration) can be set with an `MTX_` variable.

## Recordings

Sign in as `publisher` with `PUBLISH_PASSWORD`.

- `https://your-domain/list?path=live` lists what was recorded, with a download link for each part.

One hour at 2.5 Mbit/s takes about 1.1 GB, so check the size of your volume first.

## What it costs to run

The server used about 60 MB of memory and 1 to 2% of a processor core in our test with one 720p stream. The main cost is outgoing traffic: each viewer of a 2.5 Mbit/s stream uses about 1.1 GB an hour. Railway's current price per GB is on its [pricing page](https://railway.com/pricing).

## Limits

- Railway routes HTTP and TCP, so WebRTC, SRT and MoQ, which need UDP here, are off. Expect a delay of a few seconds.
- Video is passed on as it arrives, not converted. Use H.264 and AAC so that every browser can play it.
- Other services in the same Railway project can read or send RTSP over TCP on port 8554.

## Run it anywhere else

```sh
docker build -t mediamtx-web .
docker run -e PUBLISH_PASSWORD=change-me-please -p 8080:8080 -p 1935:1935 -v recordings:/data mediamtx-web
```

## Licenses

The files here are under the [MIT license](LICENSE). The image also contains [MediaMTX](https://github.com/bluenviron/mediamtx) (MIT), [Caddy](https://github.com/caddyserver/caddy) (Apache-2.0) and [hls.js](https://github.com/video-dev/hls.js) (Apache-2.0). This is a community package, not made by the MediaMTX project.

Questions: open an issue, or ask on the template's page on Railway.
