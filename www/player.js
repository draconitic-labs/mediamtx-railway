// Plays the stream named in ?s=, or "live". Checks again every 5 seconds while it is off air.
const name = new URLSearchParams(location.search).get("s") || "live";
const src = `/${name.split("/").map(encodeURIComponent).join("/")}/index.m3u8`;
const video = document.getElementById("video");
const status = document.getElementById("status");
document.title = name;

function retry(text) {
  status.textContent = text;
  setTimeout(start, 5000);
}

async function start() {
  let reply;
  try {
    reply = await fetch(src);
  } catch {
    return retry("The server did not answer. Trying again.");
  }
  if (reply.status === 401) return void (status.textContent = "This stream needs a password. Reload the page to enter it.");
  if (!reply.ok) return retry("Off air. This page starts playing when the stream does.");
  status.textContent = "";
  if (window.Hls && Hls.isSupported()) {
    const hls = new Hls();
    hls.on(Hls.Events.ERROR, (_, e) => {
      if (!e.fatal) return;
      hls.destroy();
      retry("The stream stopped. This page starts again when it does.");
    });
    hls.loadSource(src);
    hls.attachMedia(video);
  } else {
    video.src = src;
    video.onerror = () => retry("The stream stopped. This page starts again when it does.");
  }
  video.play().catch(() => {});
}

start();
