# Multisig Wallet – Class Project

A simple 2-of-3 multisig wallet (from WTF-Solidity, lesson 50), with tests.

## Goal
1. Test the wallet (done: 6 tests)
2. Fix the replay bug: add address(this) to the hash
3. Add an expiry time (like validBefore in EIP-3009)
4. Use EIP-712 signatures
5. (Extra) Connect to x402: use the multisig as the payTo address for USDC

## Setup
    git clone --recursive <this repo URL>
    cd multisig-project
    forge test -vv

## Files
- src/MultisigWallet.sol : the wallet contract
- test/MultisigWallet.t.sol : the tests (test 6 shows the bug)
