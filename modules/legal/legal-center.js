(function () {
  "use strict";
  const pages = {
    privacy: {
      title: "Kebijakan Privasi",
      intro: "Penjelasan mengenai data pribadi yang dapat diproses ketika Anda menggunakan My PLUITS.",
      sections: [
        ["1. Pengelola data", "Identitas badan usaha atau orang yang secara hukum bertindak sebagai Pengendali Data Pribadi, alamat, dan kontak privasi wajib dicantumkan sebelum layanan dibuka untuk umum. Informasi ini belum boleh dianggap final sampai identitas pengelola dikonfirmasi."],
        ["2. Data yang dapat diproses", "Bergantung pada fitur yang benar-benar Anda gunakan, data dapat mencakup identitas akun dan profil; nomor telepon atau alamat email untuk autentikasi; kontak yang Anda pilih untuk disinkronkan; isi pesan, lampiran, metadata pengiriman, serta informasi grup; data perangkat, log keamanan, dan diagnostik; serta data dukungan yang Anda kirimkan. Izin perangkat hanya diminta ketika fitur terkait digunakan."],
        ["3. Tujuan dan dasar pemrosesan", "Data digunakan untuk membuat dan mengamankan akun, mengirim serta menerima pesan dan panggilan, mengelola kontak dan grup, menyediakan integrasi Business Message, mencegah penyalahgunaan, memperbaiki layanan, memenuhi kewajiban hukum, dan menanggapi permintaan pengguna. Dasar pemrosesan ditentukan per tujuan sesuai hukum yang berlaku; persetujuan diminta ketika memang menjadi dasar yang diperlukan."],
        ["4. Pesan dan lampiran", "Isi pesan dan lampiran diproses untuk menyediakan komunikasi yang Anda minta. Rancangan enkripsi, pengelolaan kunci, pencadangan, moderasi, serta akses staf harus dijelaskan secara akurat setelah implementasi server final. Jangan menganggap enkripsi ujung-ke-ujung telah tersedia sebelum diuji dan dinyatakan aktif."],
        ["5. Pembagian data", "Data hanya dapat dibagikan kepada penyedia infrastruktur dan pemroses yang diperlukan untuk menjalankan layanan, pihak yang Anda pilih untuk menerima informasi, atau pihak berwenang jika diwajibkan hukum. Daftar pemroses, lokasi pemrosesan, dan mekanisme transfer lintas negara harus dipublikasikan setelah vendor dan server ditetapkan."],
        ["6. Penyimpanan dan penghapusan", "Data disimpan selama diperlukan untuk tujuan layanan, keamanan, penyelesaian sengketa, dan kewajiban hukum. Jadwal retensi per jenis data, masa pencadangan, serta proses penghapusan dari sistem utama dan cadangan harus ditetapkan sebelum peluncuran. Permintaan penghapusan akun harus tersedia di aplikasi dan melalui halaman web."],
        ["7. Hak pengguna", "Sesuai hukum yang berlaku, Anda dapat meminta informasi, akses, perbaikan, pembaruan, penghentian pemrosesan, penarikan persetujuan, penghapusan, atau pemenuhan hak lain yang berlaku. Permintaan harus dapat diverifikasi dan ditangani melalui saluran privasi resmi."],
        ["8. Keamanan", "PLUITS menerapkan pengamanan teknis dan organisasi yang sesuai dengan risiko, termasuk pembatasan akses, perlindungan kredensial, pencatatan keamanan, dan penanganan insiden. Tidak ada sistem yang dapat dijanjikan bebas risiko; prosedur respons insiden dan pemberitahuan wajib disiapkan."],
        ["9. Anak dan batas usia", "Ketentuan usia minimum, persetujuan orang tua atau wali, serta perlindungan pengguna anak harus ditetapkan sesuai negara tempat layanan tersedia sebelum akun anak diizinkan."],
        ["10. Perubahan dan kontak", "Versi, tanggal berlaku, dan ringkasan perubahan kebijakan harus ditampilkan. Nama pengelola, alamat, serta kontak petugas privasi atau kanal pengaduan resmi wajib diisi sebelum dokumen ini diterbitkan."]
      ]
    },
    terms: {
      title: "Ketentuan Layanan",
      intro: "Ketentuan penggunaan My PLUITS untuk komunikasi pribadi dan komunikasi bisnis.",
      sections: [
        ["1. Ruang lingkup", "My PLUITS menyediakan ruang Personal Message dan Business Message sebagai bagian dari ekosistem PLUITS. Fitur yang belum aktif atau belum tersedia di akun Anda tidak dianggap sebagai layanan yang telah dijanjikan."],
        ["2. Akun dan keamanan", "Anda wajib memberikan informasi yang benar, menjaga kerahasiaan kredensial, dan segera melaporkan akses tanpa izin. Anda bertanggung jawab atas aktivitas akun sepanjang dapat dibebankan secara sah kepada Anda. PLUITS tidak akan meminta PIN atau kata sandi melalui pesan."],
        ["3. Penggunaan yang diperbolehkan", "Gunakan layanan secara sah. Dilarang melakukan penipuan, spam, ancaman, pelecehan, eksploitasi, distribusi malware, pelanggaran privasi, pelanggaran hak cipta, atau tindakan yang mengganggu keamanan dan ketersediaan layanan."],
        ["4. Konten pengguna", "Anda tetap memiliki hak atas konten yang Anda buat sejauh diakui hukum. Anda memberi izin terbatas yang diperlukan untuk menyimpan, mengirim, menampilkan, dan memproses konten semata-mata guna menyediakan fitur yang Anda gunakan. Anda harus memiliki hak dan dasar yang sah untuk mengirim konten pihak lain."],
        ["5. Komunikasi bisnis", "Business Message hanya dapat digunakan oleh layanan PLUITS yang telah terdaftar dan diotorisasi. Pemilik usaha bertanggung jawab atas staf, isi komunikasi, informasi produk atau layanan, serta pemenuhan kewajiban kepada pelanggan."],
        ["6. Biaya dan pembayaran", "Biaya hanya berlaku jika ditampilkan secara jelas sebelum transaksi atau fitur berbayar digunakan. Tarif komunikasi personal, ketentuan kontak, Koin, biaya bisnis, pajak, pembatalan, dan pengembalian dana harus mengikuti aturan produk yang telah dipublikasikan dan disetujui pengguna. Tidak ada biaya yang boleh disimpulkan dari dokumen draf ini."],
        ["7. Ketersediaan dan perubahan", "Layanan dapat mengalami pemeliharaan, gangguan, atau perubahan. Pemberitahuan diberikan jika perubahan berdampak material. Fitur penting tidak boleh dipasarkan seolah-olah aktif apabila backend atau layanan pendukungnya belum tersedia."],
        ["8. Penangguhan dan pengakhiran", "Akses dapat dibatasi jika diperlukan untuk keamanan, pencegahan penyalahgunaan, atau kepatuhan hukum. Pengguna harus memperoleh informasi dan mekanisme keberatan yang wajar, kecuali pemberitahuan dilarang oleh hukum atau membahayakan penyelidikan."],
        ["9. Penghapusan akun", "Anda dapat mengajukan penghapusan akun melalui aplikasi dan halaman web resmi. Data yang wajib disimpan berdasarkan hukum dapat dipertahankan secara terbatas selama masa yang diwajibkan dan dijelaskan kepada pengguna."],
        ["10. Hukum dan penyelesaian sengketa", "Hukum yang berlaku, yurisdiksi, mekanisme pengaduan konsumen, dan alamat resmi penyedia harus ditetapkan setelah identitas badan usaha serta wilayah operasi dikonfirmasi."],
        ["11. Perubahan ketentuan", "Versi, tanggal berlaku, dan pemberitahuan perubahan material harus tersedia. Penggunaan setelah tanggal berlaku tunduk pada ketentuan yang sah sesuai hukum yang berlaku."]
      ]
    },
    community: {
      title: "Pedoman Komunitas",
      intro: "Standar keselamatan dan perilaku untuk menjaga komunikasi yang saling menghormati.",
      sections: [
        ["Hormati orang lain", "Jangan melakukan ancaman, perundungan, pelecehan, ujaran kebencian, intimidasi, atau mengungkap data pribadi orang lain tanpa dasar yang sah."],
        ["Jangan menipu atau menyalahgunakan layanan", "Dilarang menyamar sebagai orang atau organisasi lain, melakukan penipuan, phishing, spam, manipulasi, atau menyebarkan tautan dan file berbahaya."],
        ["Lindungi anak dan orang rentan", "Eksploitasi seksual anak, grooming, pemerasan, perdagangan manusia, dan konten yang mengeksploitasi orang rentan dilarang keras dan dapat dilaporkan kepada pihak berwenang."],
        ["Hormati hak cipta", "Bagikan hanya materi yang Anda miliki atau yang penggunaannya telah diizinkan. Tersedia proses pelaporan untuk dugaan pelanggaran hak."],
        ["Laporkan dan blokir", "Gunakan fitur lapor dan blokir jika tersedia. Laporan harus ditinjau melalui proses yang konsisten, menjaga bukti yang diperlukan, dan memberi jalur banding yang wajar."],
        ["Penegakan", "Tindakan dapat berupa penghapusan konten, pembatasan fitur, penangguhan sementara, atau penutupan akun sesuai tingkat pelanggaran dan hukum. Proses banding dan kanal laporan resmi wajib diaktifkan sebelum peluncuran publik."]
      ]
    },
    deletion: {
      title: "Penghapusan Akun",
      intro: "Anda berhak meminta penghapusan akun PLUITS dan data pribadi yang terkait, dengan pengecualian yang diwajibkan hukum.",
      sections: [
        ["Apa yang akan dihapus", "Setelah permintaan diverifikasi dan diproses, akun, profil, kontak tersimpan, preferensi, serta data lain yang tidak lagi memiliki dasar penyimpanan akan dihapus atau dianonimkan sesuai jadwal retensi yang dipublikasikan."],
        ["Data yang mungkin dipertahankan", "Catatan transaksi, keamanan, pencegahan penipuan, sengketa, atau catatan lain hanya dapat dipertahankan jika ada kewajiban atau dasar hukum yang sah. Jenis data, tujuan, dan masa retensinya harus dijelaskan sebelum layanan diluncurkan."],
        ["Sebelum mengajukan", "Pastikan Anda memahami bahwa penghapusan dapat bersifat permanen dan akses ke percakapan atau layanan dapat hilang. Pembatalan transaksi atau kewajiban bisnis yang masih berjalan dapat memerlukan penyelesaian terpisah."],
        ["Status saat ini", "Pengajuan penghapusan akun belum dapat dikirim dari prototipe ini karena autentikasi akun, layanan penghapusan server, dan halaman web publik belum terhubung. Tombol pengajuan tidak akan berpura-pura berhasil. Fitur ini wajib diaktifkan sebelum pendaftaran akun publik atau pengajuan ke toko aplikasi."]
      ]
    },
    help: {
      title: "Pusat Bantuan",
      intro: "Panduan singkat penggunaan My PLUITS.",
      sections: [
        ["Akun dan PIN", "PIN aplikasi pada versi prototipe hanya mengunci tampilan pada perangkat ini. PIN tersebut bukan kata sandi akun dan bukan autentikasi server. Jangan gunakan PIN yang sama dengan kredensial penting lainnya."],
        ["Pesan dan lampiran", "Pilih percakapan untuk membaca pesan. Gunakan tombol tambah (+) untuk memilih foto, video, atau dokumen. Pada prototipe, pesan dan lampiran bersifat sementara di perangkat dan belum tersinkron ke akun server."],
        ["Kontak, blokir, dan notifikasi", "Pengaturan kontak dapat menampilkan preferensi lokal. Pemblokiran lintas perangkat dan pengaturan notifikasi akun memerlukan layanan backend yang aktif."],
        ["Business Message", "Integrasi bisnis memerlukan layanan PLUITS yang terdaftar dan otorisasi pemilik. Formulir prototipe belum memberikan otorisasi nyata."],
        ["Hubungi dukungan", "Alamat email, formulir dukungan, dan waktu respons resmi harus ditetapkan oleh pengelola sebelum rilis publik. Jangan mengirim dokumen identitas atau data sensitif melalui kanal yang belum diverifikasi."]
      ]
    },
    about: {
      title: "Tentang My PLUITS",
      intro: "My PLUITS adalah aplikasi komunikasi dalam ekosistem PLUITS.",
      sections: [
        ["Versi aplikasi", "Versi prototipe web. Nomor versi rilis dan nomor build akan ditampilkan setelah proses rilis Android dan iOS ditetapkan."],
        ["Pengelola", "Nama badan usaha, alamat resmi, kontak, dan informasi pengembang harus dicantumkan sesuai identitas yang terdaftar pada toko aplikasi."],
        ["Dokumen dan lisensi", "Daftar komponen pihak ketiga, pustaka sumber terbuka, lisensi, atribusi, serta pemberitahuan hak cipta harus disertakan berdasarkan inventaris dependensi final."]
      ]
    }
  };

  function render(target, page, onBack) {
    const selected = pages[page] ? page : "privacy";
    const doc = pages[selected];
    target.innerHTML = '<div class="profile-subnav"><button class="back-link" id="legal-back">‹ <span>Kembali</span></button><span class="eyebrow">PUSAT BANTUAN & INFORMASI</span></div>' +
      '<div class="page-heading"><div><h1>' + doc.title + '</h1><p>' + doc.intro + '</p></div></div>' +
      '<div class="legal-draft-notice"><b>Dokumen persiapan</b><span>Belum berlaku sebagai dokumen final. Identitas pengelola, alur data nyata, penyedia layanan, retensi, dan kontak resmi harus diverifikasi sebelum publikasi.</span></div>' +
      '<div class="panel-card legal-document">' + doc.sections.map((s) => '<section class="legal-section"><h3>' + s[0] + '</h3><p>' + s[1] + '</p></section>').join("") + '</div>' +
      '<div class="panel-card legal-navigation"><h3>Dokumen dan bantuan lainnya</h3>' +
      Object.keys(pages).filter(k => k !== selected).map(k => '<button class="legal-link-row" data-legal-page="' + k + '"><span>' + pages[k].title + '</span><b>›</b></button>').join("") +
      '</div>' +
      '<div class="panel-card legal-navigation"><h3>Dokumen versi web</h3>' +
      '<a class="legal-link-row" href="./privacy-policy.html"><span>Kebijakan Privasi — halaman web</span><b>↗</b></a>' +
      '<a class="legal-link-row" href="./terms-of-service.html"><span>Ketentuan Layanan — halaman web</span><b>↗</b></a>' +
      '<a class="legal-link-row" href="./community-guidelines.html"><span>Pedoman Komunitas — halaman web</span><b>↗</b></a>' +
      '<a class="legal-link-row" href="./delete-account.html"><span>Penghapusan Akun — halaman web</span><b>↗</b></a></div>';
    target.querySelector("#legal-back").addEventListener("click", onBack);
    target.querySelectorAll("[data-legal-page]").forEach(button => button.addEventListener("click", () => render(target, button.dataset.legalPage, onBack)));
  }

  window.MyPluitsLegal = Object.freeze({ render });
})();