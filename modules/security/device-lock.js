(function () {
  "use strict";

  const STORAGE_KEY = "my-pluits-device-lock-v2";
  const LEGACY_KEY = "my-pluits-profile-app-pin";
  const ITERATIONS = 310000;

  function toBase64(bytes) {
    let binary = "";
    bytes.forEach((value) => { binary += String.fromCharCode(value); });
    return btoa(binary);
  }

  function fromBase64(value) {
    return Uint8Array.from(atob(value), (character) => character.charCodeAt(0));
  }

  async function deriveHash(pin, salt) {
    const material = await crypto.subtle.importKey(
      "raw", new TextEncoder().encode(pin), "PBKDF2", false, ["deriveBits"]
    );
    const bits = await crypto.subtle.deriveBits(
      { name: "PBKDF2", salt, iterations: ITERATIONS, hash: "SHA-256" },
      material,
      256
    );
    return toBase64(new Uint8Array(bits));
  }

  async function persistDevicePin(pin) {
    if (!/^\\d{4}$/.test(pin)) throw new Error("PIN must contain exactly four digits.");
    const salt = crypto.getRandomValues(new Uint8Array(16));
    const credential = {
      version: 2,
      algorithm: "PBKDF2-SHA256",
      iterations: ITERATIONS,
      salt: toBase64(salt),
      hash: await deriveHash(pin, salt)
    };
    localStorage.setItem(STORAGE_KEY, JSON.stringify(credential));
    localStorage.removeItem(LEGACY_KEY);
    return credential;
  }

  function constantTimeEqual(left, right) {
    if (left.length !== right.length) return false;
    let difference = 0;
    for (let index = 0; index < left.length; index += 1) {
      difference |= left.charCodeAt(index) ^ right.charCodeAt(index);
    }
    return difference === 0;
  }

  async function readStoredCredential() {
    const current = localStorage.getItem(STORAGE_KEY);
    if (current) {
      try {
        const parsed = JSON.parse(current);
        if (parsed.version === 2 && typeof parsed.salt === "string" && typeof parsed.hash === "string") {
          return parsed;
        }
      } catch (_) {}
      localStorage.removeItem(STORAGE_KEY);
    }

    const legacy = localStorage.getItem(LEGACY_KEY);
    if (legacy) {
      const legacyPin = /^\d{4}$/.test(legacy) ? legacy : (/^\d{6}$/.test(legacy) ? legacy.slice(0, 4) : "");
      localStorage.removeItem(LEGACY_KEY);
      if (legacyPin) {
        const salt = crypto.getRandomValues(new Uint8Array(16));
        const credential = { version: 2, algorithm: "PBKDF2-SHA256", iterations: ITERATIONS, salt: toBase64(salt), hash: await deriveHash(legacyPin, salt) };
        localStorage.setItem(STORAGE_KEY, JSON.stringify(credential));
        return credential;
      }
    }
    return null;
  }

  function initAppLock({ $, $$, render }) {
    const screen = $("#app-lock-screen");
    if (!screen) return;
    const form = $("#app-lock-form");
    const password = $("#app-lock-password");
    const error = $("#app-lock-error");
    const boxes = $("#pin-boxes");
    const emblem = $("#lock-emblem");
    const success = $("#lock-success");
    const recovery = $("#pin-recovery");
    const contact = $("#recovery-contact");
    const feedback = $("#recovery-feedback");
    const forgot = $("#forgot-pin");

    password.inputMode = "numeric";
    password.pattern = "[0-9]{4}";
    password.maxLength = 4;
    password.autocomplete = "one-time-code";

    let credential = null;
    let firstSetupPin = null;
    let checking = false;
    let failedAttempts = 0;

    const setMessage = (message, info = false) => {
      error.textContent = message;
      error.classList.toggle("info", info);
    };
    const paint = () => {
      [...boxes.children].forEach((box, index) => {
        box.classList.toggle("filled", index < password.value.length);
        box.classList.toggle("active", index === password.value.length && password.value.length < 4);
      });
    };
    const clickSound = () => {
      try {
        const AudioContextClass = window.AudioContext || window.webkitAudioContext;
        if (!AudioContextClass) return;
        const context = new AudioContextClass();
        const oscillator = context.createOscillator();
        const gain = context.createGain();
        oscillator.type = "sine";
        oscillator.frequency.setValueAtTime(1150, context.currentTime);
        oscillator.frequency.exponentialRampToValueAtTime(620, context.currentTime + 0.055);
        gain.gain.setValueAtTime(0.045, context.currentTime);
        gain.gain.exponentialRampToValueAtTime(0.001, context.currentTime + 0.075);
        oscillator.connect(gain);
        gain.connect(context.destination);
        oscillator.start();
        oscillator.stop(context.currentTime + 0.08);
        oscillator.onended = () => context.close();
      } catch (_) {}
    };
    const unlock = () => {
      emblem.classList.add("unlock-open");
      success.classList.add("show");
      clickSound();
      setTimeout(() => {
        $("#app").classList.add("unlocking");
        $("#app").classList.remove("app-locked");
        setTimeout(() => {
          screen.remove();
          render();
        }, 260);
      }, 230);
    };

    const saveNewPin = async (pin) => {
      credential = await persistDevicePin(pin);
    };

    const check = async () => {
      if (password.value.length !== 4 || checking) return;
      checking = true;
      setMessage("");
      try {
        if (!credential) {
          if (firstSetupPin === null) {
            firstSetupPin = password.value;
            password.value = "";
            setMessage("Ulangi PIN empat angka untuk mengonfirmasi.", true);
            paint();
            checking = false;
            password.focus();
            return;
          }
          if (password.value !== firstSetupPin) {
            firstSetupPin = null;
            password.value = "";
            setMessage("PIN tidak sama. Silakan mulai kembali.", false);
            paint();
            checking = false;
            password.focus();
            return;
          }
          await saveNewPin(password.value);
          unlock();
          return;
        }

        const candidate = await deriveHash(password.value, fromBase64(credential.salt));
        if (constantTimeEqual(candidate, credential.hash)) {
          failedAttempts = 0;
          unlock();
          return;
        }
        failedAttempts += 1;
        password.value = "";
        form.classList.remove("pin-error");
        void form.offsetWidth;
        form.classList.add("pin-error");
        setMessage(failedAttempts >= 5 ? "PIN salah. Periksa kembali dan coba lagi." : "PIN tidak sesuai. Coba lagi.");
        paint();
        checking = false;
        password.focus();
      } catch (_) {
        setMessage("Penguncian perangkat tidak tersedia. Pastikan browser mendukung Web Crypto melalui HTTPS.");
        checking = false;
      }
    };

    password.addEventListener("input", () => {
      password.value = password.value.replace(/[^0-9]/g, "").slice(0, 4);
      paint();
      if (password.value.length === 4) check();
    });
    form.addEventListener("submit", (event) => {
      event.preventDefault();
      check();
    });
    boxes.addEventListener("click", () => password.focus());

    forgot.addEventListener("click", async () => {
      try {
        // Prototype-only recovery: reset the local device lock to the published
        // test PIN. This is not PLUITS account recovery or server authentication.
        await saveNewPin("1234");
        firstSetupPin = null;
        password.value = "";
        recovery.hidden = true;
        form.hidden = false;
        forgot.hidden = false;
        setMessage("Akses akun uji lokal dipulihkan. Masukkan PIN 1234 untuk melanjutkan.", true);
        paint();
        password.focus();
      } catch (_) {
        setMessage("Akses uji tidak dapat dipulihkan di browser ini. Pastikan browser mendukung Web Crypto melalui HTTPS.");
      }
    });
    $("#recovery-back").addEventListener("click", () => {
      recovery.hidden = true;
      form.hidden = false;
      forgot.hidden = false;
      password.value = "";
      paint();
      setTimeout(() => password.focus(), 60);
    });
    $("#recovery-send").addEventListener("click", () => {
      feedback.textContent = "Pemulihan belum aktif. Tidak ada SMS atau email yang dikirim.";
      feedback.className = "recovery-feedback error";
    });
    $("#recovery-verify").addEventListener("click", () => {
      feedback.textContent = "Kode belum diverifikasi server. PIN tidak dapat diubah melalui formulir simulasi ini.";
      feedback.className = "recovery-feedback error";
    });
    $("#recovery-save").addEventListener("click", () => {
      feedback.textContent = "PIN belum diubah karena verifikasi identitas belum tersedia.";
      feedback.className = "recovery-feedback error";
    });

    readStoredCredential().then(async (saved) => {
      credential = saved;
      if (!credential) {
        // One pre-provisioned local test profile so the owner can enter without
        // a live Go identity server. The PIN is intentionally demo-only.
        await saveNewPin("1234");
        setMessage("Akun uji lokal: Bagus Kristian (@bagusks). PIN masuk: 1234. Ini bukan login akun PLUITS.", true);
      }
      paint();
      setTimeout(() => password.focus(), 80);
    }).catch(() => {
      setMessage("Tidak dapat menyiapkan penguncian perangkat. Pastikan browser mendukung Web Crypto melalui HTTPS.");
    });
  }

  window.MyPluitsSecurity = { initAppLock, setDevicePin: persistDevicePin };
})();
