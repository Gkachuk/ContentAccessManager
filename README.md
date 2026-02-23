# Content Access Manager – Production Ready

A decentralized subscription and gated-content smart contract built with **Clarity** on the **Stacks blockchain**.

The **Content Access Manager** enables creators to publish tier-restricted content while users subscribe to access different subscription levels — all powered by STX payments.

---

## 🚀 Overview

This contract allows:

* ✅ Creators to publish tier-gated content
* ✅ Users to subscribe to access tiers (Tier 1, 2, 3)
* ✅ Automatic subscription expiration tracking
* ✅ On-chain access validation
* ✅ Subscription cancellation
* ✅ Secure contract ownership transfer

Designed for production-ready Web3 platforms such as:

* Educational platforms
* Premium newsletters
* Research portals
* Streaming platforms
* Token-gated communities

---

## 🏗 Contract Architecture

---

### 🔐 Error Codes

| Code | Constant              | Meaning                      |
| ---- | --------------------- | ---------------------------- |
| u1   | `ERR-UNAUTHORIZED`    | Caller is not authorized     |
| u2   | `ERR-NO-ACCESS`       | No active subscription found |
| u3   | `ERR-INVALID-TIER`    | Invalid subscription tier    |
| u4   | `ERR-TRANSFER-FAILED` | STX transfer failed          |

---

### 📊 Data Variables

| Variable          | Type      | Description                  |
| ----------------- | --------- | ---------------------------- |
| `contract-owner`  | principal | Owner of the contract        |
| `content-counter` | uint      | Auto-incrementing content ID |

---

### 💰 Subscription Tier Pricing

All prices are denominated in micro-STX.

| Tier   | Constant           | Price (uSTX) |
| ------ | ------------------ | ------------ |
| Tier 1 | `TIER-ONE-PRICE`   | 10,000,000   |
| Tier 2 | `TIER-TWO-PRICE`   | 25,000,000   |
| Tier 3 | `TIER-THREE-PRICE` | 75,000,000   |

Each tier subscription lasts:

```
u26280 blocks (~30 days depending on block time)
```

---

## 🗂 Storage Maps

---

### 📘 `content`

Stores all created content.

```clarity
{
  creator: principal,
  title: (string-ascii 128),
  required-tier: uint,
  created-at: uint
}
```

**Fields:**

* `creator` → Content creator address
* `title` → Content title
* `required-tier` → Minimum subscription tier required
* `created-at` → Block height when created

---

### 👤 `subscriptions`

Tracks active user subscriptions.

```clarity
principal → {
  tier: uint,
  expiration: uint,
  subscribed-at: uint
}
```

**Fields:**

* `tier` → Subscription level (1–3)
* `expiration` → Block height when subscription ends
* `subscribed-at` → Block height of subscription

---

## 📌 Public Functions

---

### 1️⃣ Create Content

```clarity
(create-content (title (string-ascii 128)) (required-tier uint))
```

Creates tier-restricted content.

**Requirements:**

* `required-tier` must be:

  * u1
  * u2
  * u3

**Returns:** `content-id`

✔ Automatically stores block height and creator address.

---

### 2️⃣ Subscribe

```clarity
(subscribe (tier uint))
```

Subscribes the caller to a selected tier.

**Logic:**

* Determines tier price
* Calculates subscription duration
* Transfers STX to contract
* Stores expiration block height

**Returns:** `true`

---

### 3️⃣ Cancel Subscription

```clarity
(cancel-subscription)
```

Deletes the caller’s subscription.

**Requirement:**

* Must have an active subscription

**Returns:** `true`

---

### 4️⃣ Transfer Ownership

```clarity
(transfer-ownership (new-owner principal))
```

Transfers contract ownership.

**Requirement:**

* Only contract owner can call

---

## 📖 Read-Only Functions

---

### 🔎 Check Access

```clarity
(can-access (user principal) (content-id uint))
```

Returns `true` if:

* Content exists
* Subscription exists
* Subscription not expired
* User tier ≥ content required tier

Otherwise returns `false`.

---

### 📄 Get Subscription

```clarity
(get-subscription (user principal))
```

Returns subscription data for a user.

---

### 📄 Get Content

```clarity
(get-content (content-id uint))
```

Returns content metadata.

---

### 👑 Get Owner

```clarity
(get-owner)
```

Returns contract owner principal.

---

## 🔐 Security Design

* Tier validation enforced
* Expiration strictly based on block height
* On-chain access verification
* STX payment required before subscription activation
* Ownership transfer protected
* Defensive checks using `asserts!`
* Safe STX transfer using `try!`

---

## 📈 Example User Flow

### Creator Flow

1. Call `create-content`
2. Choose required tier (1–3)
3. Content is stored on-chain

### User Flow

1. Call `subscribe` with tier
2. STX transferred
3. Subscription stored
4. Frontend checks `can-access`
5. Access granted if valid

---

## ⚙ Deployment

Deploy using:

* Clarinet
* Stacks CLI
* Hiro Wallet

Requirements:

* STX for deployment fees
* Proper network configuration (Devnet/Testnet/Mainnet)

---

## 💡 Production Use Cases

* Online course platforms
* Premium research reports
* Subscription-based APIs
* Digital publishing
* NFT utility access gating

---

## 🔮 Possible Improvements

* Revenue distribution to creators
* Automatic renewal option
* Refund logic
* Tier upgrades/downgrades
* Multi-creator revenue split
* Event logging
* DAO-controlled pricing
* NFT-based subscription model

---

## 📜 License

MIT License


