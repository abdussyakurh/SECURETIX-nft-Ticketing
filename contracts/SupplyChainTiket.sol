// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 1. IMPORT LIBRARY ERC-721 & REENTRANCY GUARD
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

// 2. DEKLARASI CONTRACT MENGGUNAKAN ERC721URISTORAGE & REENTRANCYGUARD
contract SupplyChainTiket is ERC721URIStorage, ReentrancyGuard {
    address public owner; // Promotor Utama
    address public pendingOwner; // Calon Promotor Utama (2-Step Ownership)
    address public vendorResmi; // Vendor Venue / Petugas Check-In Gate
    bool public paused; // Status Darurat Jeda Kontrak

    // 3. AUTO INCREMENT TOKEN ID
    uint256 private nextTokenId = 1;
    uint256 public constant MAX_URI_LENGTH = 512;

    // 1. Struct & Enum Tipe Data Kustom
    enum Status {
        MINTED,
        ISSUED,
        RESOLD,
        USED
    }

    struct Tiket {
        uint256 id; // Terhubung dengan Token ID NFT
        string namaKonser;
        uint256 hargaUtama;
        uint256 batasHargaResale;
        uint256 hargaResale;
        bool isForSale;
        address currentOwner;
        Status status;
    }

    struct Riwayat {
        string aksi;
        address aktor;
        uint256 harga;
        uint256 timestamp;
    }

    // Custom Error untuk efisiensi gas maksimal
    error HanyaOwner();
    error BukanCalonOwner();
    error BukanValidatorResmi();
    error TiketSudahAda(uint256 id);
    error TiketTidakAda(uint256 id);
    error DataTidakValid();
    error TiketSudahTerjual(uint256 id);
    error TiketBelumDibeliUtama();
    error TiketSudahTerpakai(uint256 id);
    error NominalTidakSesuai(uint256 dikirim, uint256 dibutuhkan);
    error BukanPemilikPromotor();
    error BukanPemilikTiket();
    error SudahTerdaftarPenjual();
    error BelumTerdaftarPenjual();
    error TiketTidakDijual();
    error BeliKeDiriSendiri();
    error MelebihiBatasResale(uint256 hargaJual, uint256 batasMax);
    error KurangDariHargaUtama(uint256 hargaJual, uint256 hargaUtama);
    error TransferDanaGagal();
    error StokTiketHabis();
    error KuotaTiketTidakCukup(uint256 diminta, uint256 tersedia);
    error DuplikatIdTiket(uint256 id);
    error SaldoKosong();
    error KontrakSedangDijeda();

    // 2. Mappings Storage
    mapping(address => bool) public isRegisteredSeller;
    mapping(uint256 => Tiket) public daftarTiket;
    mapping(uint256 => Riwayat[]) private riwayatTiket;
    mapping(address => uint256) public pendingWithdrawals;

    // 3. Events
    event PenjualTerdaftar(address indexed penjual);
    event TiketDiBuat(uint256 indexed id, string namaKonser, uint256 hargaUtama);
    event TiketDibeli(uint256 indexed id, address indexed pembeli, uint256 harga);
    event TiketResaleDidaftarkan(uint256 indexed id, uint256 hargaResale);
    event TiketResaleDibatalkan(uint256 indexed id, address indexed pemilik);
    event TiketResaleDibeli(uint256 indexed id, address indexed penjual, address indexed pembeli, uint256 harga);
    event StatusUpdated(uint256 indexed id, Status status, address indexed actor);
    event DanaDitambahkan(address indexed penerima, uint256 jumlah);
    event DanaDitarik(address indexed penerima, uint256 jumlah);
    event VendorResmiUpdated(address indexed vendorLama, address indexed vendorBaru);
    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event ContractPausedStateChanged(bool isPaused, address indexed by);

    // CONSTRUCTOR ERC-721
    constructor(address _vendorResmi) ERC721("Tiket Konser NFT", "TKT") {
        // Perbaikan Butir D1: Pastikan alamat vendor gate bukan address(0)
        if (_vendorResmi == address(0)) revert DataTidakValid();
        owner = msg.sender;
        vendorResmi = _vendorResmi;
    }

    // Modifiers
    modifier onlyOwner() {
        if (msg.sender != owner) revert HanyaOwner();
        _;
    }

    modifier onlyVendorOrOwner() {
        if (msg.sender != owner && msg.sender != vendorResmi) revert BukanValidatorResmi();
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert KontrakSedangDijeda();
        _;
    }

    // 4. FUNGSI INTERNAL MINT NFT
    function mint(address to, uint256 tokenId, string memory metadataURI) internal {
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, metadataURI);
    }

    // Helper Internal untuk Catat Riwayat Transaksi
    function _catatRiwayat(uint256 _id, string memory _aksi, address _aktor, uint256 _harga) internal {
        riwayatTiket[_id].push(Riwayat({
            aksi: _aksi,
            aktor: _aktor,
            harga: _harga,
            timestamp: block.timestamp
        }));
    }

    // Perbaikan Butir D2: Sinkronisasi kepemilikan struct daftarTiket dengan token ERC-721
    // jika terjadi transfer langsung melalui transferFrom / safeTransferFrom
    function _update(address to, uint256 tokenId, address auth) internal override returns (address) {
        address from = _ownerOf(tokenId);

        if (from != address(0) && to != address(0) && daftarTiket[tokenId].id != 0) {
            Tiket storage item = daftarTiket[tokenId];
            // Cegah transfer langsung di luar sistem jika tiket sedang aktif di-listing resale
            if (item.isForSale && auth != address(0)) {
                revert DataTidakValid();
            }
            if (item.currentOwner != to) {
                item.currentOwner = to;
                if (item.status == Status.MINTED && from == owner) {
                    item.status = Status.ISSUED;
                }
                _catatRiwayat(tokenId, "DIRECT_NFT_TRANSFER", to, 0);
            }
        }

        return super._update(to, tokenId, auth);
    }

    // ==================================================
    // ADMIN / KONTROL AKSES & KEADAAN DARURAT
    // ==================================================
    function setVendorResmi(address _vendorBaru) external onlyOwner {
        if (_vendorBaru == address(0)) revert DataTidakValid();
        address vendorLama = vendorResmi;
        vendorResmi = _vendorBaru;
        emit VendorResmiUpdated(vendorLama, _vendorBaru);
    }

    function transferOwnership(address _newOwner) external onlyOwner {
        if (_newOwner == address(0)) revert DataTidakValid();
        pendingOwner = _newOwner;
        emit OwnershipTransferStarted(owner, _newOwner);
    }

    function acceptOwnership() external {
        if (msg.sender != pendingOwner) revert BukanCalonOwner();
        address previousOwner = owner;
        owner = pendingOwner;
        pendingOwner = address(0);
        emit OwnershipTransferred(previousOwner, owner);
    }

    function setPaused(bool _status) external onlyOwner {
        paused = _status;
        emit ContractPausedStateChanged(_status, msg.sender);
    }

    // ==================================================
    // 0. FITUR PENDAFTARAN PENJUAL MANDIRI
    // ==================================================
    function daftarSebagaiPenjual() external whenNotPaused {
        if (isRegisteredSeller[msg.sender]) revert SudahTerdaftarPenjual();

        isRegisteredSeller[msg.sender] = true;

        emit PenjualTerdaftar(msg.sender);
    }

    // ==================================================
    // 1. MEMBUAT TIKET KONSER DAN MINT NFT
    // ==================================================
    function buatTiket(
        string calldata _namaKonser,
        uint256 _hargaUtama,
        uint256 _batasHargaResale,
        string calldata _metadataURI
    ) external onlyOwner whenNotPaused returns (uint256) {
        // Perbaikan Butir D1 & Tahap 1C: Validasi nama konser, harga, dan panjang URI
        if (
            bytes(_namaKonser).length == 0 ||
            _hargaUtama == 0 ||
            _batasHargaResale < _hargaUtama ||
            bytes(_metadataURI).length == 0 ||
            bytes(_metadataURI).length > MAX_URI_LENGTH
        ) {
            revert DataTidakValid();
        }

        // Generasi Token ID otomatis & simpan state terlebih dahulu (CEI)
        uint256 tokenId = nextTokenId;
        if (daftarTiket[tokenId].id != 0) revert TiketSudahAda(tokenId);

        nextTokenId++;

        daftarTiket[tokenId] = Tiket({
            id: tokenId,
            namaKonser: _namaKonser,
            hargaUtama: _hargaUtama,
            batasHargaResale: _batasHargaResale,
            hargaResale: 0,
            isForSale: false,
            currentOwner: owner,
            status: Status.MINTED
        });

        _catatRiwayat(tokenId, "TICKET_MINTED", msg.sender, _hargaUtama);
        emit TiketDiBuat(tokenId, _namaKonser, _hargaUtama);

        // Minting NFT dilakukan setelah state diperbarui
        mint(owner, tokenId, _metadataURI);

        return tokenId;
    }

    // ==================================================
    // 2. MEMBELI TIKET UTAMA & TRANSFER NFT
    // ==================================================
    // Perbaikan Butir B1 & B2: nonReentrant + pola Checks-Effects-Interactions (CEI)
    function beliTiketUtama(uint256 _id) external payable nonReentrant whenNotPaused {
        Tiket storage item = daftarTiket[_id];

        // 1. CHECKS
        if (item.id == 0) revert TiketTidakAda(_id);
        if (msg.sender == owner) revert BeliKeDiriSendiri();
        if (item.currentOwner != owner || ownerOf(_id) != owner) revert BukanPemilikPromotor();
        if (item.status != Status.MINTED) revert TiketSudahTerjual(_id);
        if (msg.value != item.hargaUtama) revert NominalTidakSesuai(msg.value, item.hargaUtama);

        // 2. EFFECTS (Update state & transfer NFT sebelum pengiriman ETH)
        item.currentOwner = msg.sender;
        item.status = Status.ISSUED;

        _transfer(owner, msg.sender, _id);

        _catatRiwayat(_id, "PRIMARY_PURCHASED", msg.sender, msg.value);
        emit TiketDibeli(_id, msg.sender, msg.value);
        emit StatusUpdated(_id, Status.ISSUED, msg.sender);

        // 3. INTERACTIONS (Transfer 100% dana ke Promotor)
        (bool success, ) = payable(owner).call{value: msg.value}("");
        if (!success) revert TransferDanaGagal();
    }

    // ==================================================
    // 2B. MEMBELI BEBERAPA TIKET UTAMA SEKALIGUS (VALIDASI STOK ON-CHAIN)
    // ==================================================
    function beliTiketUtamaBatch(uint256[] calldata _ids) external payable nonReentrant whenNotPaused {
        uint256 jumlahDiminta = _ids.length;
        if (jumlahDiminta == 0) revert DataTidakValid();
        if (msg.sender == owner) revert BeliKeDiriSendiri();

        uint256 totalHarga = 0;

        // 1. CHECKS & 2. EFFECTS untuk setiap tiket yang dibeli
        for (uint256 j = 0; j < jumlahDiminta; j++) {
            uint256 tid = _ids[j];

            // Cegah duplikasi ID tiket di dalam array _ids
            for (uint256 k = 0; k < j; k++) {
                if (_ids[k] == tid) revert DuplikatIdTiket(tid);
            }

            Tiket storage item = daftarTiket[tid];

            if (item.id == 0) revert TiketTidakAda(tid);
            if (item.currentOwner != owner || ownerOf(tid) != owner) revert BukanPemilikPromotor();
            if (item.status != Status.MINTED) revert TiketSudahTerjual(tid);

            totalHarga += item.hargaUtama;

            item.currentOwner = msg.sender;
            item.status = Status.ISSUED;

            _transfer(owner, msg.sender, tid);

            _catatRiwayat(tid, "PRIMARY_PURCHASED", msg.sender, item.hargaUtama);
            emit TiketDibeli(tid, msg.sender, item.hargaUtama);
            emit StatusUpdated(tid, Status.ISSUED, msg.sender);
        }

        if (msg.value != totalHarga) revert NominalTidakSesuai(msg.value, totalHarga);

        // 3. INTERACTIONS (Transfer total dana ke Promotor dalam 1 kali panggilan)
        (bool success, ) = payable(owner).call{value: msg.value}("");
        if (!success) revert TransferDanaGagal();
    }

    // ==================================================
    // 3A. MENDAFTARKAN TIKET UNTUK RESALE (LISTING)
    // ==================================================
    function daftarkanResale(uint256 _id, uint256 _hargaResale) external whenNotPaused {
        Tiket storage item = daftarTiket[_id];

        // Perbaikan Butir D2: Validasi status MINTED, listing ganda, dan kesesuaian ownerOf ERC-721
        if (item.id == 0) revert TiketTidakAda(_id);
        if (item.currentOwner != msg.sender || ownerOf(_id) != msg.sender) revert BukanPemilikTiket();
        if (!isRegisteredSeller[msg.sender]) revert BelumTerdaftarPenjual();
        if (item.status == Status.MINTED) revert TiketBelumDibeliUtama();
        if (item.status == Status.USED) revert TiketSudahTerpakai(_id);
        if (item.isForSale) revert DataTidakValid();
        if (_hargaResale == 0 || _hargaResale > item.batasHargaResale) {
            revert MelebihiBatasResale(_hargaResale, item.batasHargaResale);
        }
        if (_hargaResale < item.hargaUtama) {
            revert KurangDariHargaUtama(_hargaResale, item.hargaUtama);
        }

        item.hargaResale = _hargaResale;
        item.isForSale = true;

        _catatRiwayat(_id, "TICKET_LISTED_FOR_RESALE", msg.sender, _hargaResale);
        emit TiketResaleDidaftarkan(_id, _hargaResale);
    }

    // ==================================================
    // 3A-2. MEMBATALKAN LISTING TIKET RESALE
    // ==================================================
    function batalkanResale(uint256 _id) external whenNotPaused {
        Tiket storage item = daftarTiket[_id];

        if (item.id == 0) revert TiketTidakAda(_id);
        if (item.currentOwner != msg.sender || ownerOf(_id) != msg.sender) revert BukanPemilikTiket();
        if (!item.isForSale) revert TiketTidakDijual();
        if (item.status == Status.USED) revert TiketSudahTerpakai(_id);

        item.isForSale = false;
        item.hargaResale = 0;

        _catatRiwayat(_id, "TICKET_RESALE_CANCELLED", msg.sender, 0);
        emit TiketResaleDibatalkan(_id, msg.sender);
    }

    // ==================================================
    // 3B. MEMBELI TIKET RESALE & TRANSFER NFT (PULL-PAYMENT ANTI-DoS)
    // ==================================================
    function beliResale(uint256 _id) external payable nonReentrant whenNotPaused {
        Tiket storage item = daftarTiket[_id];

        // 1. CHECKS
        if (item.id == 0) revert TiketTidakAda(_id);
        if (!item.isForSale) revert TiketTidakDijual();
        if (item.currentOwner == msg.sender) revert BeliKeDiriSendiri();
        if (item.status == Status.USED) revert TiketSudahTerpakai(_id);
        if (msg.value != item.hargaResale) revert NominalTidakSesuai(msg.value, item.hargaResale);

        address penjualLama = item.currentOwner;
        if (ownerOf(_id) != penjualLama) revert BukanPemilikTiket();

        // Hitung Royalti Promotor (10%) dan Dana Penjual (90%)
        uint256 royalti = (msg.value * 10) / 100;
        uint256 danaPenjual = msg.value - royalti;

        // 2. EFFECTS (Pembaruan State, Akumulasi Saldo Pull-Payment & Transfer NFT)
        item.currentOwner = msg.sender;
        item.isForSale = false;
        item.hargaResale = 0;
        item.status = Status.RESOLD;

        pendingWithdrawals[owner] += royalti;
        pendingWithdrawals[penjualLama] += danaPenjual;

        _transfer(penjualLama, msg.sender, _id);

        _catatRiwayat(_id, "RESALE_PURCHASED", msg.sender, msg.value);
        emit DanaDitambahkan(owner, royalti);
        emit DanaDitambahkan(penjualLama, danaPenjual);
        emit TiketResaleDibeli(_id, penjualLama, msg.sender, msg.value);
        emit StatusUpdated(_id, Status.RESOLD, msg.sender);
    }

    // ==================================================
    // 3C. PENARIKAN DANA PENJUALAN RESALE & ROYALTI (PULL-PAYMENT)
    // ==================================================
    function tarikDana() external nonReentrant {
        uint256 jumlah = pendingWithdrawals[msg.sender];
        if (jumlah == 0) revert SaldoKosong();

        // 1. EFFECTS (Nolkan saldo sebelum mengirim ETH)
        pendingWithdrawals[msg.sender] = 0;

        emit DanaDitarik(msg.sender, jumlah);

        // 2. INTERACTIONS
        (bool success, ) = payable(msg.sender).call{value: jumlah}("");
        if (!success) revert TransferDanaGagal();
    }

    // ==================================================
    // 4. VERIFIKASI MASUK VENUE (CHECK-IN AT GATE)
    // ==================================================
    function checkInTiket(uint256 _id) external onlyVendorOrOwner {
        Tiket storage item = daftarTiket[_id];

        if (item.id == 0) revert TiketTidakAda(_id);
        if (item.status == Status.MINTED) revert TiketBelumDibeliUtama();
        if (item.status == Status.USED) revert TiketSudahTerpakai(_id);
        if (ownerOf(_id) != item.currentOwner) revert BukanPemilikTiket();

        item.isForSale = false;
        item.hargaResale = 0;
        item.status = Status.USED;

        _catatRiwayat(_id, "TICKET_CHECKIN", msg.sender, 0);
        emit StatusUpdated(_id, Status.USED, msg.sender);
    }

    // ==================================================
    // 5. FUNGSI CEK PEMILIK NFT
    // ==================================================
    function getOwner(uint256 tokenId) public view returns (address) {
        require(_ownerOf(tokenId) != address(0), "NFT tidak ditemukan");
        return ownerOf(tokenId);
    }

    // ==================================================
    // 6. MELIHAT DATA TIKET
    // ==================================================
    function getTiket(uint256 _id) external view returns (
        string memory namaKonser,
        uint256 hargaUtama,
        uint256 batasHargaResale,
        uint256 hargaResale,
        bool isForSale,
        address currentOwner,
        Status status
    ) {
        Tiket memory item = daftarTiket[_id];
        if (item.id == 0) revert TiketTidakAda(_id);

        return (
            item.namaKonser,
            item.hargaUtama,
            item.batasHargaResale,
            item.hargaResale,
            item.isForSale,
            item.currentOwner,
            item.status
        );
    }

    // ==================================================
    // 7. MELIHAT RIWAYAT TIKET
    // ==================================================
    function getHistory(uint256 _id) external view returns (Riwayat[] memory) {
        if (daftarTiket[_id].id == 0) revert TiketTidakAda(_id);
        return riwayatTiket[_id];
    }
}