const hre = require("hardhat");
const fs = require("fs");
const path = require("path");
require("dotenv").config();

async function main() {
  const signers = await hre.ethers.getSigners();
  if (signers.length < 1) {
    throw new Error("Tidak ada akun signer. Periksa PRIVATE_KEY di file .env.");
  }

  const promotor = signers[0];

  // Ambil VENDOR_ADDRESS dari .env; jika kosong dan jalan di localhost, gunakan signers[1]
  let vendorGateAddress = (process.env.VENDOR_ADDRESS || "").trim();
  if (!vendorGateAddress) {
    if (signers.length < 2) {
      throw new Error("VENDOR_ADDRESS belum diisi di file .env.");
    }
    vendorGateAddress = signers[1].address;
  }

  if (!hre.ethers.isAddress(vendorGateAddress) || vendorGateAddress === hre.ethers.ZeroAddress) {
    throw new Error(`Alamat Vendor Gate tidak valid: ${vendorGateAddress}`);
  }
  vendorGateAddress = hre.ethers.getAddress(vendorGateAddress);

  const balanceWei = await hre.ethers.provider.getBalance(promotor.address);

  console.log("====================================================");
  console.log("Network          :", hre.network.name);
  console.log("Deploying SupplyChainTiket...");
  console.log("Promotor (Owner) :", promotor.address);
  console.log("Saldo Promotor   :", hre.ethers.formatEther(balanceWei), "ETH");
  console.log("Vendor Gate      :", vendorGateAddress);

  if (balanceWei === 0n) {
    throw new Error("Saldo ETH Promotor 0. Pastikan akun Promotor memiliki SepoliaETH.");
  }

  const SupplyChainTiket = await hre.ethers.getContractFactory("SupplyChainTiket");
  const kontrak = await SupplyChainTiket.connect(promotor).deploy(vendorGateAddress);
  await kontrak.waitForDeployment();

  const contractAddress = await kontrak.getAddress();
  const network = await hre.ethers.provider.getNetwork();

  console.log("Contract Address :", contractAddress);
  console.log("Chain ID         :", Number(network.chainId));
  console.log("====================================================");

  const deploymentData = {
    contractName: "SupplyChainTiket",
    address: contractAddress,
    owner: promotor.address,
    vendorResmi: vendorGateAddress,
    chainId: Number(network.chainId),
    network: hre.network.name,
    deployedAt: new Date().toISOString()
  };

  const jsonPayload = JSON.stringify(deploymentData, null, 2);

  // Simpan ke root proyek (./deployment.json)
  const rootOutPath = path.join(__dirname, "..", "deployment.json");
  fs.writeFileSync(rootOutPath, jsonPayload, "utf8");
  console.log("Saved:", rootOutPath);

  // Sinkronkan otomatis ke ./frontend/deployment.json
  const frontendDir = path.join(__dirname, "..", "frontend");
  if (fs.existsSync(frontendDir)) {
    const frontendOutPath = path.join(frontendDir, "deployment.json");
    fs.writeFileSync(frontendOutPath, jsonPayload, "utf8");
    console.log("Saved:", frontendOutPath);
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});