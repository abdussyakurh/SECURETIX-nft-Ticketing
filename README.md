# SECURETIX — Supply Chain Tiket Konser NFT (Anti-Scalping)

**SECURETIX** adalah aplikasi terdesentralisasi (DApp) untuk manajemen, distribusi, dan verifikasi tiket konser berbasis Smart Contract Ethereum (**ERC-721**). Sistem ini mencegah praktik calo (*scalping*) dan pemalsuan tiket melalui pembatasan harga jual kembali (*resale cap*), pembagian royalti promotor otomatis sebesar 10% dengan mekanisme *pull-payment*, serta pencatatan jejak riwayat kepemilikan (*provenance*) secara transparan di atas blockchain.

---

## Fitur Utama

* **Minting Tiket NFT (Promotor):** Penerbitan tiket konser baru secara satuan maupun *batch* dengan pengemasan metadata on-chain (kategori, tanggal, jam, lokasi venue, serta plafon harga resale maksimum).
* **Pasar Utama (Primary Market):** Pembelian tiket resmi langsung dari Promotor (`Account 1`) menggunakan ETH.
* **Pasar Sekunder Terkontrol (Anti-Scalping):**
  * Penonton wajib mendaftar sebagai penjual resmi (`daftarSebagaiPenjual`) sebelum menjual kembali tiketnya.
  * Smart Contract menolak transaksi jika harga resale melebihi batas maksimum yang ditetapkan Promotor (`MelebihiBatasResale`).
  * Pembagian dana otomatis (90% penjual dan 10% royalti promotor) yang dapat ditarik kapan saja melalui mekanisme *pull-payment* (`tarikDana`).
  * Fitur pembatalan penawaran tiket sebelum terjual (`batalkanResale`).
* **Verifikasi & Check-In Venue (Gate):** Validasi keaslian tiket di pintu masuk oleh Promotor atau Vendor Gate resmi (`Account 2`), yang mengunci status tiket menjadi `USED` agar tidak dapat digunakan ganda.
* **Audit Trail & Provenance:** Pelacakan riwayat lengkap setiap tiket mulai dari *minting*, pembelian utama, listing/pembelian sekunder, hingga *check-in*.
* **Dual Wallet Mode:** Mendukung perpindahan instan antar akun pengujian Hardhat di sidebar maupun koneksi langsung melalui ekstensi **MetaMask** browser.

---

## Struktur Proyek

```text
tiket-blockchain-lab/
├── contracts/          # Kode sumber Smart Contract Solidity (SupplyChainTiket.sol)
├── scripts/            # Skrip deployment kontrak ke jaringan Hardhat
├── test/               # Pengujian unit Smart Contract
├── frontend/           # Antarmuka Web3 (HTML, CSS, Vanilla JS + Ethers.js v6)
│   ├── index.html      # Halaman utama aplikasi
│   ├── style.css       # Styling antarmuka & komponen kartu tiket
│   ├── app.js          # Logika interaksi Web3, state, & render 7 halaman
│   └── ABI.js          # Konfigurasi RPC, alamat kontrak default, & ABI
├── deployment.json     # Alamat kontrak hasil deploy & chain ID
└── hardhat.config.js   # Konfigurasi compiler Solidity & jaringan localhost
```

---

## Prasyarat Sistem

1. **Node.js** (versi 18 atau lebih baru, disarankan LTS v20/v22) & **npm**
2. **Browser Modern** (Chrome / Edge / Brave) dengan ekstensi **MetaMask** *(opsional)*

---

## Cara Instalasi & Menjalankan Aplikasi

Buka terminal di dalam direktori utama proyek (**`tiket-blockchain-lab`**) dan jalankan langkah-langkah berikut:

### 1. Instalasi Dependensi
```bash
cd tiket-blockchain-lab
npm install
```

### 2. Jalankan Node Blockchain Lokal (Terminal 1)
Nyalakan jaringan Ethereum lokal menggunakan Hardhat pada `http://127.0.0.1:8545` (Chain ID `31337`):
```bash
npx hardhat node
```
*(Biarkan terminal ini tetap berjalan selama aplikasi digunakan).*

### 3. Compile & Deploy Smart Contract (Terminal 2)
Buka tab terminal baru di folder `tiket-blockchain-lab`, lalu kompilasi dan *deploy* kontrak ke jaringan localhost:
```bash
npx hardhat compile
npx hardhat run scripts/deploy.js --network localhost
```
*(Catatan: Setiap kali `npx hardhat node` di-restart, ulangi perintah deploy ini dan pastikan alamat kontrak pada `deployment.json` serta `frontend/ABI.js` sudah sesuai).*

### 4. Jalankan Antarmuka Web Frontend (Terminal 3)
Buka tab terminal baru, masuk ke direktori `frontend`, lalu jalankan server lokal menggunakan `npx serve`:
```bash
cd frontend
npx serve
```
Buka browser dan akses URL lokal yang tampil di terminal (misalnya `http://localhost:3000`).

---

## Panduan Penggunaan Aplikasi

### A. Pemilihan Akun & Peran (Sidebar Kiri)
Gunakan dropdown **Pilih Akun Aktif** pada panel **Web3 Wallet** di sidebar kiri (atau klik **Hubungkan MetaMask**) untuk berpindah peran saat simulasi:

| Akun Simulasi | Peran di Sistem | Hak Akses Utama |
| :--- | :--- | :--- |
| **Account 1 [Promotor]** | Owner Smart Contract | Menerbitkan tiket baru (*Mint Tiket*), menarik royalti resale, dan melakukan *Check-In* di gate. |
| **Account 2 [Vendor Gate]** | Petugas Gerbang Venue | Melakukan validasi dan *Check-In* tiket pengunjung di pintu masuk venue. |
| **Account 3, 4, dst.** | Penonton / Pembeli | Membeli tiket utama, mendaftar sebagai penjual sekunder, menjual/membeli tiket resale, dan menarik dana penjualan. |

---

### B. Alur Penggunaan Setiap Halaman

1. **Dashboard**
   * Menampilkan ringkasan total tiket yang di-mint, stok pasar utama, tiket aktif di pasar sekunder, jumlah tiket yang sudah *check-in*, grafik distribusi status, serta log aktivitas transaksi terbaru.

2. **Mint Tiket (Khusus Promotor)**
   * Pilih **Account 1 [Promotor]** di sidebar kiri.
   * Isi **Nama Konser**, **Kategori Acara**, **Jam & Tanggal Acara**, **Jumlah Kuota Tiket (1–25)**, **Lokasi Venue**, **Harga Utama (ETH)**, dan **Batas Maksimum Resale (ETH)**.
   * Periksa kartu pratinjau di panel kanan, lalu klik **Mint & Terbitkan Tiket**.

3. **Event List**
   * Menampilkan katalog seluruh konser yang tersedia beserta sisa kuota pasar utama dan pasar sekunder.
   * Gunakan kolom pencarian atau filter kategori/tanggal, lalu klik **Lihat Detail** pada kartu tiket untuk membuka rincian acara.

4. **Ticket Purchase (Pembelian Pasar Utama)**
   * Ganti akun di sidebar kiri ke akun penonton (misalnya **Account 3**).
   * Pilih konser pada dropdown, masukkan **Jumlah Tiket** yang ingin dibeli, lalu klik **Beli Tiket Utama**. Status tiket akan berubah dari `MINTED` menjadi `ISSUED`.

5. **My Tiket**
   * Menampilkan daftar seluruh tiket NFT yang dimiliki oleh wallet yang sedang aktif.
   * Gunakan filter status di bagian atas atau klik **Lihat Detail** pada kartu untuk mengecek Token ID, alamat pemilik sah, dan jejak riwayat transaksi (*provenance*).

6. **Sekunder Tiket (Pasar Sekunder & Pull-Payment)**
   * **Menjual Tiket (Tab `Penjualan Tiket Sekunder`):**
     1. Klik **Daftar Menjadi Penjual** pada panel kiri *(wajib dilakukan sekali per akun)*.
     2. Pada panel kanan, pilih tiket milik Anda, isi **Harga Jual Resale (ETH)** *(antara harga utama hingga batas maksimal promotor)*, lalu klik **Daftarkan Tiket**.
     3. Klik **Batalkan Listing** jika ingin menarik kembali tiket sebelum terjual.
   * **Membeli Tiket Resale (Tab `Pembelian Tiket Sekunder`):**
     1. Ganti akun di sidebar ke pembeli lain (misalnya **Account 4**).
     2. Pilih tiket yang tersedia dan klik **Beli Tiket Sekunder** *(90% dana dialokasikan ke penjual dan 10% royalti ke promotor)*.
   * **Menarik Dana (`Tarik Dana`):**
     * Penjual maupun Promotor dapat mencairkan akumulasi saldo penjualan/royalti kapan saja melalui tombol **Tarik Dana** pada tab **Penjualan Tiket Sekunder**.

7. **Verification & Check-In**
   * **Check-In Venue (Tab `Check-In Venue (Gate)`):**
     * Pilih **Account 1 [Promotor]** atau **Account 2 [Vendor Gate]** di sidebar kiri, pilih ID tiket pengunjung, lalu klik **Proses Check-In Gate**. Status tiket berubah permanen menjadi `USED` agar tidak bisa dipakai ulang.
   * **Audit Keaslian (Tab `Audit & Keaslian Tiket`):**
     * Masukkan **ID Tiket** untuk memverifikasi alamat pemilik sah saat ini dan seluruh kronologi transaksi tiket dari awal pencetakan hingga *check-in*.