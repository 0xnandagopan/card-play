# 🃏 Card-Play — Provably Fair Card Play with Zero-Knowledge Proofs

> **UNO card experiments with UltraHonk and zkVerify**
>
> Card-Play demonstrates provably fair card shuffling and dealing for a 108-card UNO deck using
> [Noir](https://noir-lang.org/) ZK circuits, the [Aztec UltraHonk](https://github.com/AztecProtocol/aztec-packages) proving backend,
> and [Horizen Labs' zkVerify / Kurier](https://www.horizenlabs.io/) relayer service for on-chain proof attestation on **Base Sepolia**.

---

## Overview

Card-Play provides a minimal, end-to-end example of **verifiable card game mechanics** using zero-knowledge proofs. It covers two critical game actions:

1. **Shuffle** — A 108-card UNO deck is shuffled using a deterministic Fisher-Yates algorithm driven by a Pedersen-hashed random seed. A ZK proof attests that the shuffled deck is a valid permutation of the original deck (no cards added, removed, or duplicated).

2. **Deal** — Cards are dealt from the shuffled deck (7 cards to each of 4 players). Each player's hand is committed with a unique salt via Pedersen hashing. A ZK proof attests that the claimed hand commitments match the true deal from the shuffled deck.

Both proofs are generated locally using the **UltraHonk** backend, verified optimistically on submission, and then aggregated and settled on-chain via the **Kurier relayer** on the **zkVerify testnet** with attestation posted to **Base Sepolia** (chain ID `84532`).

---

## Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                         index.ts (Entrypoint)                    │
│                                                                  │
│  1. Load 108-card UNO deck (UUID field elements)                 │
│  2. Shuffle deck  ──►  shuffle_deck() from Noir circuit export   │
│  3. Prove shuffle ──►  generateProof(SHUFFLE)                    │
│  4. Verify shuffle ─►  verifyProof(SHUFFLE) via Kurier           │
│  5. Deal hands    ──►  deal_hands() from Noir circuit export     │
│  6. Commit hands  ──►  calculate_hand_commitment() per player    │
│  7. Prove deal    ──►  generateProof(DEAL)                       │
│  8. Verify deal   ──►  verifyProof(DEAL) via Kurier              │
└──────────────────────────────────────────────────────────────────┘
         │                          │                     │
         ▼                          ▼                     ▼
  ┌─────────────┐        ┌──────────────────┐   ┌────────────────┐
  │ Noir Circuits│        │   prove.ts       │   │   Kurier API   │
  │ (assist,     │        │  ┌────────────┐  │   │                │
  │  shuffle,    │◄───────│  │ setupProver│  │   │ ► register-vk  │
  │  deal)       │        │  │ registerVk │──┼──►│ ► submit-proof │
  │              │        │  │ genProof   │  │   │ ► job-status   │
  │              │        │  │ verifyProof│  │   │                │
  └─────────────┘        │  └────────────┘  │   │  ▼ Aggregation │
                          └──────────────────┘   │  ▼ Base Sepolia│
                                                 └────────────────┘
```

---

## ZK Tech Stack

| Component                 | Version / Detail                                                                     |
| ------------------------- | ------------------------------------------------------------------------------------ |
| **Noir**                  | [`@noir-lang/noir_js@1.0.0-beta.6`](https://noir-lang.org/)                          |
| **Proving Backend**       | [`@aztec/bb.js@0.84.0`](https://github.com/AztecProtocol/aztec-packages) (UltraHonk) |
| **Proof Relayer**         | [Horizen Labs — Kurier](https://www.horizenlabs.io/) relayer service                 |
| **Aggregation Chain**     | Base Sepolia (chain ID `84532`)                                                      |
| **Verification Explorer** | [zkVerify Testnet Subscan](https://zkverify-testnet.subscan.io/)                     |
| **Runtime**               | Node.js with [`tsx`](https://github.com/privatenumber/tsx) (TypeScript)              |
| **Package Manager**       | pnpm `10.28.2`                                                                       |

---

## Project Structure

```
card-play/
├── circuits/                     # Noir workspace
│   ├── Nargo.toml                # Workspace config (members: assist, shuffle, deal)
│   ├── assist/                   # Shared library crate
│   │   ├── Nargo.toml
│   │   └── src/lib.nr            # shuffle, deal, commitment helpers
│   ├── shuffle/                  # Shuffle proving circuit
│   │   ├── Nargo.toml
│   │   └── src/main.nr
│   ├── deal/                     # Deal proving circuit
│   │   ├── Nargo.toml
│   │   └── src/main.nr
│   ├── export/                   # Codegen'd TS bindings (gitignored)
│   └── target/                   # Compiled circuit JSON + generated artifacts
├── index.ts                      # Main entrypoint — orchestrates full flow
├── prove.ts                      # Proof pipeline: setup, generate, register, verify
├── utils.ts                      # Hex conversion, ABI loading & validation helpers
├── type.ts                       # CircuitKind enum (SHUFFLE, DEAL)
├── payloads_and_respones/        # Captured Kurier request/response payloads (gitignored)
├── aggregations/                 # Aggregation results from zkVerify (gitignored)
├── logs/                         # Execution logs (gitignored)
├── .env.copy                     # Environment variable template
├── .gitignore
├── package.json
├── pnpm-lock.yaml
└── README.md
```

---

## Prerequisites

- **Node.js** ≥ 18
- **pnpm** ≥ 10 (specified via `packageManager` field in `package.json`)
- **Nargo** (Noir toolchain) — needed only if you want to re-compile circuits
- A **Kurier API key** from [Horizen Labs](https://www.horizenlabs.io/) for proof submission and on-chain verification

---

## Setup & Installation

```bash
# 1. Clone the repository
git clone https://github.com/0xnandagopan/card-play.git
cd card-play

# 2. Install dependencies
pnpm install

# 3. Configure environment variables (see section below)
cp .env.copy .env
# Edit .env with your Kurier credentials
```

### Compiling Circuits (optional)

Pre-compiled circuit artifacts are included in `circuits/target/`. To re-compile from source:

```bash
cd circuits
nargo compile
```

---

## Environment Variables

Create a `.env` file in the project root (use `.env.copy` as a template):

```env
## Horizen Labs' Kurier configs
KURIER_URL=""       # Kurier relayer API base URL
KURIER_API=""       # Your Kurier API key
```

| Variable     | Description                                        |
| ------------ | -------------------------------------------------- |
| `KURIER_URL` | Base URL of the Kurier relayer service             |
| `KURIER_API` | API key for authenticating with the Kurier service |

---

## Usage

Once the environment is configured, run the full proof generation and verification pipeline:

```bash
tsx index.ts
```

This single command will:

1. Register verification keys for both circuits on Kurier
2. Shuffle the deck and generate + verify the shuffle proof
3. Deal hands, compute commitments, and generate + verify the deal proof
4. Poll Kurier until each proof is aggregated and settled on-chain

---

## Known Issues

- **Shuffle circuit verification** — Proof verification of the Shuffle circuit at the Kurier end is currently failing. Deal circuit verification works as expected.

---
