window.CONTRACT_ADDRESS = "0xF035c88907f85b5deeE309Dbe164733Da542920a";
const DEFAULT_CONTRACT_ADDRESS = window.CONTRACT_ADDRESS;
window.RPC_URL = "https://ethereum-sepolia-rpc.publicnode.com";
window.EXPECTED_CHAIN_ID = 11155111; // Sepolia Testnet

const CONTRACT_ABI = [
    // VIEW / READ FUNCTIONS
    {
        "inputs": [],
        "name": "owner",
        "outputs": [{ "internalType": "address", "name": "", "type": "address" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "pendingOwner",
        "outputs": [{ "internalType": "address", "name": "", "type": "address" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "vendorResmi",
        "outputs": [{ "internalType": "address", "name": "", "type": "address" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "paused",
        "outputs": [{ "internalType": "bool", "name": "", "type": "bool" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "MAX_URI_LENGTH",
        "outputs": [{ "internalType": "uint256", "name": "", "type": "uint256" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "address", "name": "", "type": "address" }],
        "name": "isRegisteredSeller",
        "outputs": [{ "internalType": "bool", "name": "", "type": "bool" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "address", "name": "", "type": "address" }],
        "name": "pendingWithdrawals",
        "outputs": [{ "internalType": "uint256", "name": "", "type": "uint256" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "tokenId", "type": "uint256" }],
        "name": "getOwner",
        "outputs": [{ "internalType": "address", "name": "", "type": "address" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "tokenId", "type": "uint256" }],
        "name": "getTiket",
        "outputs": [
            { "internalType": "string", "name": "namaKonser", "type": "string" },
            { "internalType": "uint256", "name": "hargaUtama", "type": "uint256" },
            { "internalType": "uint256", "name": "batasResale", "type": "uint256" },
            { "internalType": "uint256", "name": "hargaResale", "type": "uint256" },
            { "internalType": "bool", "name": "isForSale", "type": "bool" },
            { "internalType": "address", "name": "currentOwner", "type": "address" },
            { "internalType": "uint8", "name": "status", "type": "uint8" }
        ],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "tokenId", "type": "uint256" }],
        "name": "tokenURI",
        "outputs": [{ "internalType": "string", "name": "", "type": "string" }],
        "stateMutability": "view",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "tokenId", "type": "uint256" }],
        "name": "getHistory",
        "outputs": [
            {
                "components": [
                    { "internalType": "string", "name": "aksi", "type": "string" },
                    { "internalType": "address", "name": "aktor", "type": "address" },
                    { "internalType": "uint256", "name": "harga", "type": "uint256" },
                    { "internalType": "uint256", "name": "timestamp", "type": "uint256" }
                ],
                "internalType": "struct SupplyChainTiket.Riwayat[]",
                "name": "",
                "type": "tuple[]"
            }
        ],
        "stateMutability": "view",
        "type": "function"
    },

    // WRITE / TRANSACTION FUNCTIONS
    {
        "inputs": [
            { "internalType": "string", "name": "_namaKonser", "type": "string" },
            { "internalType": "uint256", "name": "_hargaUtama", "type": "uint256" },
            { "internalType": "uint256", "name": "_batasResale", "type": "uint256" },
            { "internalType": "string", "name": "_tokenURI", "type": "string" }
        ],
        "name": "buatTiket",
        "outputs": [{ "internalType": "uint256", "name": "", "type": "uint256" }],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "_tokenId", "type": "uint256" }],
        "name": "beliTiketUtama",
        "outputs": [],
        "stateMutability": "payable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256[]", "name": "_ids", "type": "uint256[]" }],
        "name": "beliTiketUtamaBatch",
        "outputs": [],
        "stateMutability": "payable",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "daftarSebagaiPenjual",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [
            { "internalType": "uint256", "name": "_tokenId", "type": "uint256" },
            { "internalType": "uint256", "name": "_hargaResale", "type": "uint256" }
        ],
        "name": "daftarkanResale",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "_tokenId", "type": "uint256" }],
        "name": "batalkanResale",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "_tokenId", "type": "uint256" }],
        "name": "beliResale",
        "outputs": [],
        "stateMutability": "payable",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "tarikDana",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "uint256", "name": "_tokenId", "type": "uint256" }],
        "name": "checkInTiket",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "address", "name": "_vendorBaru", "type": "address" }],
        "name": "setVendorResmi",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "address", "name": "_newOwner", "type": "address" }],
        "name": "transferOwnership",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [],
        "name": "acceptOwnership",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },
    {
        "inputs": [{ "internalType": "bool", "name": "_status", "type": "bool" }],
        "name": "setPaused",
        "outputs": [],
        "stateMutability": "nonpayable",
        "type": "function"
    },

    // EVENTS
    {
        "anonymous": false,
        "inputs": [{ "indexed": true, "internalType": "address", "name": "penjual", "type": "address" }],
        "name": "PenjualTerdaftar",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "uint256", "name": "id", "type": "uint256" },
            { "indexed": false, "internalType": "string", "name": "namaKonser", "type": "string" },
            { "indexed": false, "internalType": "uint256", "name": "hargaUtama", "type": "uint256" }
        ],
        "name": "TiketDiBuat",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "uint256", "name": "id", "type": "uint256" },
            { "indexed": true, "internalType": "address", "name": "pembeli", "type": "address" },
            { "indexed": false, "internalType": "uint256", "name": "harga", "type": "uint256" }
        ],
        "name": "TiketDibeli",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "uint256", "name": "id", "type": "uint256" },
            { "indexed": false, "internalType": "uint256", "name": "hargaResale", "type": "uint256" }
        ],
        "name": "TiketResaleDidaftarkan",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "uint256", "name": "id", "type": "uint256" },
            { "indexed": true, "internalType": "address", "name": "pemilik", "type": "address" }
        ],
        "name": "TiketResaleDibatalkan",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "uint256", "name": "id", "type": "uint256" },
            { "indexed": true, "internalType": "address", "name": "penjual", "type": "address" },
            { "indexed": true, "internalType": "address", "name": "pembeli", "type": "address" },
            { "indexed": false, "internalType": "uint256", "name": "harga", "type": "uint256" }
        ],
        "name": "TiketResaleDibeli",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "uint256", "name": "id", "type": "uint256" },
            { "indexed": false, "internalType": "uint8", "name": "status", "type": "uint8" },
            { "indexed": true, "internalType": "address", "name": "actor", "type": "address" }
        ],
        "name": "StatusUpdated",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "address", "name": "penerima", "type": "address" },
            { "indexed": false, "internalType": "uint256", "name": "jumlah", "type": "uint256" }
        ],
        "name": "DanaDitambahkan",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "address", "name": "penerima", "type": "address" },
            { "indexed": false, "internalType": "uint256", "name": "jumlah", "type": "uint256" }
        ],
        "name": "DanaDitarik",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "address", "name": "vendorLama", "type": "address" },
            { "indexed": true, "internalType": "address", "name": "vendorBaru", "type": "address" }
        ],
        "name": "VendorResmiUpdated",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "address", "name": "previousOwner", "type": "address" },
            { "indexed": true, "internalType": "address", "name": "newOwner", "type": "address" }
        ],
        "name": "OwnershipTransferStarted",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": true, "internalType": "address", "name": "previousOwner", "type": "address" },
            { "indexed": true, "internalType": "address", "name": "newOwner", "type": "address" }
        ],
        "name": "OwnershipTransferred",
        "type": "event"
    },
    {
        "anonymous": false,
        "inputs": [
            { "indexed": false, "internalType": "bool", "name": "isPaused", "type": "bool" },
            { "indexed": true, "internalType": "address", "name": "by", "type": "address" }
        ],
        "name": "ContractPausedStateChanged",
        "type": "event"
    },

    // CUSTOM ERRORS
    { "inputs": [], "name": "HanyaOwner", "type": "error" },
    { "inputs": [], "name": "BukanCalonOwner", "type": "error" },
    { "inputs": [], "name": "BukanValidatorResmi", "type": "error" },
    { "inputs": [{ "internalType": "uint256", "name": "id", "type": "uint256" }], "name": "TiketSudahAda", "type": "error" },
    { "inputs": [{ "internalType": "uint256", "name": "tokenId", "type": "uint256" }], "name": "TiketTidakAda", "type": "error" },
    { "inputs": [], "name": "DataTidakValid", "type": "error" },
    { "inputs": [{ "internalType": "uint256", "name": "tokenId", "type": "uint256" }], "name": "TiketSudahTerjual", "type": "error" },
    { "inputs": [], "name": "StokTiketHabis", "type": "error" },
    {
        "inputs": [
            { "internalType": "uint256", "name": "diminta", "type": "uint256" },
            { "internalType": "uint256", "name": "tersedia", "type": "uint256" }
        ],
        "name": "KuotaTiketTidakCukup",
        "type": "error"
    },
    { "inputs": [{ "internalType": "uint256", "name": "id", "type": "uint256" }], "name": "DuplikatIdTiket", "type": "error" },
    { "inputs": [], "name": "TiketBelumDibeliUtama", "type": "error" },
    { "inputs": [{ "internalType": "uint256", "name": "tokenId", "type": "uint256" }], "name": "TiketSudahTerpakai", "type": "error" },
    {
        "inputs": [
            { "internalType": "uint256", "name": "dibayar", "type": "uint256" },
            { "internalType": "uint256", "name": "seharusnya", "type": "uint256" }
        ],
        "name": "NominalTidakSesuai",
        "type": "error"
    },
    { "inputs": [], "name": "BukanPemilikPromotor", "type": "error" },
    { "inputs": [], "name": "BukanPemilikTiket", "type": "error" },
    { "inputs": [], "name": "SudahTerdaftarPenjual", "type": "error" },
    { "inputs": [], "name": "BelumTerdaftarPenjual", "type": "error" },
    { "inputs": [], "name": "TiketTidakDijual", "type": "error" },
    { "inputs": [], "name": "BeliKeDiriSendiri", "type": "error" },
    {
        "inputs": [
            { "internalType": "uint256", "name": "hargaResale", "type": "uint256" },
            { "internalType": "uint256", "name": "batasMaks", "type": "uint256" }
        ],
        "name": "MelebihiBatasResale",
        "type": "error"
    },
    {
        "inputs": [
            { "internalType": "uint256", "name": "hargaJual", "type": "uint256" },
            { "internalType": "uint256", "name": "hargaUtama", "type": "uint256" }
        ],
        "name": "KurangDariHargaUtama",
        "type": "error"
    },
    { "inputs": [], "name": "TransferDanaGagal", "type": "error" },
    { "inputs": [], "name": "SaldoKosong", "type": "error" },
    { "inputs": [], "name": "KontrakSedangDijeda", "type": "error" }
];