# Permintaan Penghapusan Akun My PLUITS

**Status:** Spesifikasi implementasi — belum aktif

## Kanal yang wajib tersedia
1. Dari aplikasi: Profil & Pengaturan → Hapus akun.
2. Dari web publik: halaman penghapusan akun khusus yang dapat dibuka tanpa login untuk membaca petunjuk dan memulai permintaan.
3. Permintaan harus diverifikasi secara aman tanpa meminta kata sandi melalui email atau chat.

## Alur pengguna
1. Jelaskan konsekuensi penghapusan dan data yang akan dihapus.
2. Tampilkan transaksi atau kewajiban yang masih berjalan jika relevan.
3. Minta konfirmasi eksplisit dan autentikasi ulang.
4. Buat nomor referensi permintaan dan tampilkan statusnya.
5. Hapus atau anonimkan data yang tidak memiliki dasar penyimpanan setelah verifikasi.
6. Beri tahu pengguna ketika proses selesai atau jika ada data yang wajib dipertahankan, berikut dasar dan masa retensinya.

## Data dan sistem yang harus dicakup
Akun dan profil, kredensial dan sesi, kontak, grup, pesan, lampiran, story, metadata, log, cadangan, perangkat tertaut, integrasi bisnis, data staf, dan data pada pemroses pihak ketiga. Pengecualian hukum harus didokumentasikan per kategori.

## Persyaratan backend
- Endpoint permintaan, verifikasi identitas, status, pembatalan dalam masa yang ditentukan jika sesuai, dan audit trail.
- Idempotensi agar permintaan ganda tidak menghasilkan proses ganda.
- Pencabutan sesi dan token setelah permintaan diterima sesuai kebijakan.
- Penghapusan pada penyimpanan utama, indeks pencarian, antrean, cache, dan pemroses pihak ketiga.
- Retensi cadangan yang terbatas dan terdokumentasi.
- Notifikasi status yang tidak membocorkan data sensitif.

## Status prototipe
Belum ada endpoint penghapusan akun yang terhubung pada prototipe web. Jangan menampilkan notifikasi sukses atau menerima formulir seolah-olah permintaan telah dikirim sampai backend dan halaman web publik tersedia serta diuji.
