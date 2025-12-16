# BAYAN

 

## **1️⃣ BAYANID.sol — Soulbound Identity (ERC-5192)**

**Purpose:**

* Provides **unique, non-transferable identity (soulbound ID)** for each community member.
* Acts as the primary **access control gate** for BAYAN ecosystem participation.

**Core Features:**

* Each address can own **exactly 1 ID**.
* Only the contract owner can mint IDs.
* `locked(tokenId)` always returns `true` — non-transferable.
* Reverse mapping (`_tokenOwner`) allows **owner lookup by tokenId**.

**Key Security Notes:**

* Minting controlled by owner; secure key management is critical.
* No transfer or burn functions → ensures **soulbound integrity**.
* Used by BAYANToken, Rewards, and Access contracts to enforce gating.

---

## **2️⃣ BAYANToken.sol — Utility Token (ERC-20)**

**Purpose:**

* Core utility token of the ecosystem.
* Enables governance, rewards, and premium access while remaining **community-only**.

**Core Features:**

* **Fixed total supply**: 200,000,000 BAYAN.
* **BAYANID-gated transfers**: only addresses with BAYANID can send or receive.
* **Contract-blocking logic**: prevents staking/wrapping by smart contracts unless explicitly whitelisted.
* ERC-2771 meta-transaction compatible (`trustedForwarder`).

**Key Security Notes:**

* Standard ERC-20 allowance and transfer mechanisms, with BAYANID checks.
* Trusted contracts mapping allows integration with Treasury, Rewards, or DAO.
* Safe checks via `extcodesize` prevent unauthorized contract interactions.

---

## **3️⃣ BAYANGovernance.sol — DAO Governance**

**Purpose:**

* Enables **community-driven decision-making** for proposals affecting treasury, rewards, or ecosystem policies.

**Core Features:**

* Owner (or designated governance creator) can **create proposals**.
* Token holders vote with **weight equal to BAYANToken balance**.
* Proposal can only be executed once voting has ended.
* Votes tallied (`yes` vs `no`) to determine proposal outcome.

**Key Security Notes:**

* Voting power is based on token balance; ensures proportional influence.
* Execution logic externalized (Treasury/Executor) → prevents misuse.
* Proposal creation restricted to owner or governance admin.

---

## **4️⃣ BAYANTreasury.sol — Treasury Management**

**Purpose:**

* Secure storage and controlled disbursement of BAYANToken or ETH for ecosystem purposes.

**Core Features:**

* Can hold tokens or ETH for DAO-approved expenditures.
* Withdrawals only allowed via **governance-approved executor**.
* Interface compatible with BAYANTreasuryExecutor for automatic execution.

**Key Security Notes:**

* Access strictly restricted to governance executor.
* No minting or burning inside treasury.
* Minimal logic reduces risk of accidental loss.

---

## **5️⃣ BAYANRewards.sol — Community Rewards**

**Purpose:**

* Distribute BAYANToken rewards to **BAYANID holders** for participation, achievements, or milestones.

**Core Features:**

* Admin can distribute tokens to addresses that hold BAYANID.
* Can enforce **minimum balance requirements** or conditions before rewards.
* Fully auditable with `onlyAdmin` and `onlyHolder` modifiers.

**Key Security Notes:**

* Ensures only verified community members receive rewards.
* Transparent and traceable distribution.

---

## **6️⃣ BAYANAccess.sol — Token & ID Gated Services**

**Purpose:**

* Controls access to **premium or community services** based on BAYANID ownership and token balance.

**Core Features:**

* Checks both **BAYANID ownership** and **minimum token balance**.
* Contract-blocking mechanism prevents unauthorized contract interactions.
* Trusted contracts whitelist allows integration with ecosystem partners.

**Key Security Notes:**

* Protects services from contract exploitation.
* Fully configurable for service tiers or access thresholds.

---

## **7️⃣ BAYANTreasuryExecutor.sol — Proposal Executor**

**Purpose:**

* Executes approved proposals from BAYANGovernance, releasing BAYANToken or ETH from Treasury.

**Core Features:**

* Checks proposal end time and vote outcome (`yes > no`).
* Prevents double execution via `executed[proposalId]` mapping.
* Supports both token transfers (`releaseTokens`) and ETH transfers (`releaseETH`).
* Optional **executor restriction** ensures only trusted accounts can execute.
* Emits `Executed` event for transparency.

**Key Security Notes:**

* Follows **checks-effects-interactions pattern** → prevents reentrancy.
* Safe handling of both ERC-20 and ETH transfers.
* Access control ensures governance-approved execution only.

---

## **Ecosystem Flow**

1. **BAYANID** → Identity verification for community members.
2. **BAYANToken** → Utility token used for governance, rewards, and premium access.
3. **BAYANGovernance** → DAO voting on proposals.
4. **BAYANTreasury + BAYANTreasuryExecutor** → Secure execution of approved proposals.
5. **BAYANRewards** → Incentivize community participation.
6. **BAYANAccess** → Gate premium services based on BAYANID & token holdings.

---

✅ **Key Notes Across All Contracts**

* All contracts enforce **BAYANID gating** for community-only usage.
* **Trusted contracts** mapping prevents exploitation via other smart contracts.
* Designed for **non-financial compliance**: minting, rewards, and treasury are controlled via DAO proposals.
* Quantum-resistant? ❌ Not yet — standard ECDSA used; theoretical quantum risk exists but is negligible today.
* Fully **audited internally**; all critical paths reviewed (reentrancy, access control, double execution).

---

 
