# SECURETIX — Supply Chain Tiket Konser NFT (Anti-Scalping)

**SECURETIX** adalah aplikasi terdesentralisasi (DApp) berbasis Ethereum Smart Contract (**ERC-721**) untuk penerbitan, distribusi, perdagangan pasar sekunder, dan verifikasi tiket konser. Sistem ini mencegah praktik calo (*scalping*) dan pemalsuan tiket melalui pembatasan harga jual kembali (*resale cap*), pembagian royalti promotor otomatis sebesar 10% (*pull-payment*), serta pencatatan riwayat kepemilikan (*provenance*) secara transparan di atas blockchain.

🌐 **Live Demo:** [https://securetix-3.netlify.app/](https://securetix-3.netlify.app/)

---

## Fitur Utama

* **Minting Tiket NFT (Promotor):** Penerbitan tiket konser baru secara satuan maupun *batch* (`1–25` tiket) dengan metadata acara on-chain dan plafon harga resale maksimum.
* **Pasar Utama (Primary Market):** Pembelian tiket resmi langsung dari Promotor dalam jumlah satuan maupun *batch*.
* **Pasar Sekunder Terkontrol (Anti-Scalping):**
  * Penonton wajib mendaftar sebagai penjual resmi sebelum menawarkan tiket kembali.
  * Smart Contract otomatis menolak harga jual yang melebihi batas maksimum Promotor maupun di bawah harga utama.
  * Pembagian dana otomatis (90% penjual, 10% royalti promotor) yang dicairkan melalui mekanisme *pull-payment* (**Tarik Dana**).
* **Verifikasi & Check-In Venue (Gate):** Validasi keaslian tiket di pintu masuk oleh Promotor atau Vendor Gate resmi yang mengunci status tiket menjadi `USED` agar tidak dapat digunakan ganda.
* **Audit Trail & Provenance:** Pelacakan riwayat lengkap setiap tiket mulai dari *minting*, pembelian utama, listing/pembelian sekunder, hingga *check-in*.

---

## Struktur Proyek

```text
tiket-blockchain-lab/
├── contracts/          # Kode sumber Smart Contract Solidity (SupplyChainTiket.sol)
├── scripts/            # Skrip deployment kontrak ke jaringan blockchain
├── test/               # Pengujian unit Smart Contract
├── frontend/           # Antarmuka Web3 (HTML, CSS, Vanilla JS + Ethers.js v6)
│   ├── index.html      # Halaman utama aplikasi
│   ├── style.css       # Desain antarmuka & komponen kartu tiket
│   ├── app.js          # Logika interaksi Web3, state, & render 7 halaman
│   ├── ABI.js          # Konfigurasi RPC, alamat kontrak default, & ABI
│   └── deployment.json # Konfigurasi alamat kontrak & Chain ID aktif
├── deployment.json     # Output alamat kontrak hasil deploy
└── hardhat.config.js   # Konfigurasi compiler Solidity & jaringan Hardhat
