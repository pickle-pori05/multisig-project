// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MultisigWallet.sol";

contract MultisigWalletTest is Test {
    MultisigWallet wallet;

    // 3 owners. We keep their private keys so we can sign in the test.
    address[] owners;
    uint256[] keys;

    address bob = makeAddr("bob");

    function setUp() public {
        // Make 3 owners with private keys
        for (uint256 i = 0; i < 3; i++) {
            (address owner, uint256 key) = makeAddrAndKey(string(abi.encodePacked("owner", vm.toString(i))));
            owners.push(owner);
            keys.push(key);
        }
        // The contract needs signatures sorted by address (small -> large)
        _sortOwners();

        // 2-of-3 multisig
        wallet = new MultisigWallet(owners, 2);

        // Put 10 ETH in the wallet
        vm.deal(address(wallet), 10 ether);
    }

    // ---------- helpers ----------

    // Sort owners and keys together by address
    function _sortOwners() internal {
        for (uint256 i = 0; i < owners.length; i++) {
            for (uint256 j = i + 1; j < owners.length; j++) {
                if (owners[j] < owners[i]) {
                    (owners[i], owners[j]) = (owners[j], owners[i]);
                    (keys[i], keys[j]) = (keys[j], keys[i]);
                }
            }
        }
    }

    // One owner signs the hash, the same way a wallet like MetaMask would
    function _sign(uint256 key, bytes32 txHash) internal pure returns (bytes memory) {
        bytes32 ethHash = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", txHash));
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, ethHash);
        return abi.encodePacked(r, s, v); // 65 bytes
    }

    // Hash of "send `amount` ETH to bob" for this wallet's current nonce
    function _hashSendToBob(MultisigWallet w, uint256 amount) internal view returns (bytes32) {
        return w.encodeTransactionData(bob, amount, "", w.nonce(), block.chainid);
    }

    // ---------- tests ----------

    // Test 1: 2 of 3 owners sign -> money is sent
    function test_TwoOwnersCanSend() public {
        bytes32 txHash = _hashSendToBob(wallet, 1 ether);
        bytes memory sigs = abi.encodePacked(_sign(keys[0], txHash), _sign(keys[1], txHash));

        wallet.execTransaction(bob, 1 ether, "", sigs);

        assertEq(bob.balance, 1 ether);
        assertEq(wallet.nonce(), 1);
    }

    // Test 2: only 1 signature -> fails
    function test_RevertWhen_OnlyOneSignature() public {
        bytes32 txHash = _hashSendToBob(wallet, 1 ether);
        bytes memory sigs = _sign(keys[0], txHash);

        vm.expectRevert(bytes("WTF5006"));
        wallet.execTransaction(bob, 1 ether, "", sigs);
    }

    // Test 3: a stranger signs -> fails
    function test_RevertWhen_StrangerSigns() public {
        (, uint256 strangerKey) = makeAddrAndKey("stranger");
        bytes32 txHash = _hashSendToBob(wallet, 1 ether);
        bytes memory sigs = abi.encodePacked(_sign(keys[0], txHash), _sign(strangerKey, txHash));

        vm.expectRevert(bytes("WTF5007")); // stranger is not an owner (or wrong order)
        wallet.execTransaction(bob, 1 ether, "", sigs);
    }

    // Test 4: the same owner signs twice -> fails
    function test_RevertWhen_SameOwnerTwice() public {
        bytes32 txHash = _hashSendToBob(wallet, 1 ether);
        bytes memory sig = _sign(keys[0], txHash);

        vm.expectRevert(bytes("WTF5007"));
        wallet.execTransaction(bob, 1 ether, "", abi.encodePacked(sig, sig));
    }

    // Test 5: use the same signatures again -> fails, because nonce changed
    function test_RevertWhen_ReuseSignatures() public {
        bytes32 txHash = _hashSendToBob(wallet, 1 ether);
        bytes memory sigs = abi.encodePacked(_sign(keys[0], txHash), _sign(keys[1], txHash));

        wallet.execTransaction(bob, 1 ether, "", sigs);

        vm.expectRevert(bytes("WTF5007"));
        wallet.execTransaction(bob, 1 ether, "", sigs);
    }

    // Test 6: VULNERABILITY DEMO
    // A second wallet with the same owners accepts the signatures
    // that were made for the first wallet (cross-wallet replay).
    // After you fix the contract (add address(this) to the hash),
    // change this test so it expects a revert.
    function test_Vulnerability_ReplayOnSecondWallet() public {
        MultisigWallet wallet2 = new MultisigWallet(owners, 2);
        vm.deal(address(wallet2), 10 ether);

        // Owners sign ONLY for wallet 1
        bytes32 txHash = _hashSendToBob(wallet, 1 ether);
        bytes memory sigs = abi.encodePacked(_sign(keys[0], txHash), _sign(keys[1], txHash));
        wallet.execTransaction(bob, 1 ether, "", sigs);

        // An attacker copies the same signatures to wallet 2... and it works
        wallet2.execTransaction(bob, 1 ether, "", sigs);

        assertEq(bob.balance, 2 ether); // Bob got money from BOTH wallets
    }
}
