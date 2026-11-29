(function (root, factory) {
  const api = factory();
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  if (root) root.MyPluitsSafeMedia = api;
})(typeof globalThis !== "undefined" ? globalThis : this, function () {
  "use strict";

  function safeMediaURL(value, kind) {
    if (typeof value !== "string" || value.length === 0 || value.length > 36_000_000) return "";
    if (!["image", "video", "file"].includes(kind)) return "";
    const url = value.trim();
    if (!url || /[\u0000-\u0020"'<>\\]/.test(url)) return "";

    if (url.length > 8192 && !url.startsWith("data:")) return "";
    if (/^https:\/\//i.test(url)) {
      try {
        const parsed = new URL(url);
        const allowedHosts = new Set(["images.unsplash.com", "baguskristiansianturi.github.io"]);
        if (parsed.protocol !== "https:" || parsed.username || parsed.password || (parsed.port && parsed.port !== "443") || !allowedHosts.has(parsed.hostname.toLowerCase())) return "";
        return url;
      } catch (_) {
        return "";
      }
    }
    if (/^blob:https:\/\//i.test(url) || /^blob:http:\/\/localhost(?::\d+)?\//i.test(url)) return url;

    const base64 = "[a-z0-9+/]+={0,2}";
    if (kind === "image" && new RegExp("^data:image\\/(?:jpeg|png|webp|gif);base64," + base64 + "$", "i").test(url)) return url;
    if (kind === "video" && new RegExp("^data:video\\/(?:mp4|webm|quicktime|3gpp);base64," + base64 + "$", "i").test(url)) return url;
    if (kind === "file" && new RegExp("^data:(?:application\\/(?:pdf|zip|msword|vnd\\.ms-excel|vnd\\.ms-powerpoint|vnd\\.openxmlformats-officedocument\\.[a-z0-9.+-]+)|text\\/(?:plain|csv));base64," + base64 + "$", "i").test(url)) return url;

    return "";
  }

  return Object.freeze({ safeMediaURL });
});
