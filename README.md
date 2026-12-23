# QMS Daily Check-in

A simple on-chain activity passport for **QMS Testnet** (chain ID 19480).

Any wallet can check in once per UTC day. The contract tracks each wallet's
current streak, best streak and total check-ins, and emits a `CheckedIn`
event. No funds are held, there are no admin keys and no upgradeability —
it is a pure proof-of-presence registry that other QMS apps can read
(`profileOf(address)`, `usersPage(offset, limit)`).

## Why

Testnet programs run streaks and daily-activity campaigns, but the streak
state usually lives off-chain where users cannot verify it. Putting the
check-in on QMS makes the streak public, verifiable in the explorer, and
reusable by any other builder (quests, raffles, reputation).

## Layout

- `contracts/QMSDailyCheckin.sol` — the contract (Solidity 0.8.24, MIT)
- `web/index.html` — single-file frontend: connect wallet, switch/add
  QMS Testnet, check in, see your streak. No build step, no dependencies.
- `abi.json`, `bytecode.txt` — compiled output (solc 0.8.28, optimizer 200)

## Network

- RPC: https://rpc.testnet.qms.finance
- Explorer: https://testnet.qmsscan.io
- Chain ID: 19480 (0x4c18)

## Status

Live on QMS Testnet.

- Contract: `0xf86A5A1794F7d566D830b872Ab3CC3aD263Ae2F7`
  https://testnet.qmsscan.io/address/0xf86A5A1794F7d566D830b872Ab3CC3aD263Ae2F7
- Deploy tx: `0xbf2e723858d2cd06c9ef611a2e049091fe362ac3f4ad8b70fa413720d8f1fcfb`
- Demo: https://hen999.github.io/qms-daily-checkin/
