cd "$HOME/⭐️MyProjects/multisig-project"
cat > README.md << 'EOF'
# Multisig Wallet – Class Project

Class project, MSc Télécom SudParis.

## Original code

- Source: WTF-Solidity, lesson 50 "MultisigWallet"
  https://github.com/AmazingAng/WTF-Solidity/tree/main/50_MultisigWallet
- Author: AmazingAng (@0xAA_Science, wtf.academy)
- License: MIT
- A simplified teaching version of Gnosis Safe (about 150 lines)
- `src/MultisigWallet.sol` is the original code, not changed.

## Steps we did

1. Installed Git and Foundry (a tool to build and test smart contracts)
2. Made a new project with `forge init multisig-project`
3. Copied the original contract into `src/MultisigWallet.sol`
4. Wrote 6 tests in `test/MultisigWallet.t.sol` (with help from AI)
5. Ran `forge test -vv`: all 6 tests pass

## Test results

1. 2 of 3 owners sign -> money is sent
2. Only 1 signature -> blocked
3. A non-owner signs -> blocked
4. The same owner signs twice -> blocked
5. The same signatures are used again -> blocked
6. Signatures also work on another wallet with the same owners -> **bug (replay attack)**

## Setup

    git clone --recursive https://github.com/pickle-pori05/multisig-project.git
    cd multisig-project
    forge test -vv
EOF
git add README.md
git commit -m "Simplify README"
git push
