# methodVault

A Clarity smart contract for registering and managing intellectual property rights of educational methodologies on the Stacks blockchain. methodVault provides immutable, timestamped proof of ownership using cryptographic hashes, enabling secure licensing and commercial use tracking.

## Overview

methodVault enables educators, content creators, and institutions to:
- Register educational methodologies with cryptographic proof of ownership
- Establish verifiable timestamps for IP claims
- Transfer ownership of registered methodologies
- Define and manage licensing terms for commercial use
- Track all methodologies owned by a principal

## Features

- **Immutable Registration**: Register educational methodologies using SHA256 hashes with on-chain proof
- **Ownership Management**: Transfer methodology ownership between principals
- **Licensing System**: Set, update, and revoke licensing terms for commercial use
- **Ownership Verification**: Public verification of methodology ownership claims
- **Owner Tracking**: Query all methodologies registered by a specific principal
- **Administrative Controls**: Contract owner can enable/disable new registrations
- **Timestamping**: Automatic block height recording for all registrations

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 3
- **Hash Algorithm**: SHA256 (32-byte buffer)
- **Maximum Methodologies per Owner**: 100

### Data Structures

#### Methodology Registry
```clarity
{
    owner: principal,
    title: (string-ascii 256),
    description: (string-utf8 1024),
    registered-at: uint
}
```

#### License Information
```clarity
{
    is-licensed: bool,
    license-type: (string-ascii 64),
    terms: (string-utf8 512)
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Caller is not the contract owner |
| u101 | err-already-registered | Methodology hash is already registered |
| u102 | err-not-found | Methodology or license not found |
| u103 | err-unauthorized | Caller is not authorized for this action |
| u104 | err-invalid-hash | Invalid methodology hash provided |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or later
- [Node.js](https://nodejs.org/) v16 or later (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd methodVault
```

2. Install dependencies:
```bash
cd methodVault_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering a Methodology

To register a new educational methodology, you need to provide:
- A SHA256 hash of your methodology content (32-byte buffer)
- A title (ASCII string, max 256 characters)
- A description (UTF-8 string, max 1024 characters)

```clarity
;; Generate SHA256 hash of your methodology off-chain
;; Example using JavaScript: crypto.createHash('sha256').update(content).digest()

(contract-call? .methodVault register-methodology
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; methodology hash
    "Advanced Problem-Based Learning Framework"                           ;; title
    u"A comprehensive methodology for implementing PBL in STEM education") ;; description
```

### Querying a Methodology

```clarity
;; Get full methodology information
(contract-call? .methodVault get-methodology
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Check if a methodology is registered
(contract-call? .methodVault is-registered
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)

;; Get the owner of a methodology
(contract-call? .methodVault get-methodology-owner
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Transferring Ownership

Only the current owner can transfer a methodology:

```clarity
(contract-call? .methodVault transfer-methodology
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; methodology hash
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)                        ;; new owner address
```

### Setting Licensing Terms

Define licensing terms for commercial use:

```clarity
(contract-call? .methodVault set-license
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; methodology hash
    "Creative Commons BY-NC-SA 4.0"                                      ;; license type
    u"Non-commercial use permitted with attribution. Share-alike required. Commercial use requires written permission and licensing fee.")
```

### Revoking a License

```clarity
(contract-call? .methodVault revoke-license
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Verifying Ownership

Anyone can verify ownership claims:

```clarity
(contract-call? .methodVault verify-ownership
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; methodology hash
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)                        ;; claimed owner
```

### Querying Owner's Methodologies

```clarity
(contract-call? .methodVault get-owner-methodologies
    'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)
```

## Contract Functions Documentation

### Public Functions

#### `register-methodology`
Registers a new educational methodology on-chain.

**Parameters:**
- `methodology-hash` (buff 32): SHA256 hash of the methodology content
- `title` (string-ascii 256): Methodology title
- `description` (string-utf8 1024): Detailed description

**Returns:** `(response (buff 32) uint)`

**Errors:**
- `err-unauthorized`: Registry is disabled
- `err-already-registered`: Hash already exists

---

#### `transfer-methodology`
Transfers ownership of a methodology to a new principal.

**Parameters:**
- `methodology-hash` (buff 32): Hash of the methodology to transfer
- `new-owner` principal: Address of the new owner

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found`: Methodology doesn't exist
- `err-unauthorized`: Caller is not the current owner

---

#### `set-license`
Sets or updates licensing information for a methodology.

**Parameters:**
- `methodology-hash` (buff 32): Hash of the methodology
- `license-type` (string-ascii 64): Type of license (e.g., "CC BY-NC-SA 4.0")
- `terms` (string-utf8 512): License terms and conditions

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found`: Methodology doesn't exist
- `err-unauthorized`: Caller is not the owner

---

#### `revoke-license`
Marks a methodology's license as revoked (not licensed).

**Parameters:**
- `methodology-hash` (buff 32): Hash of the methodology

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found`: Methodology or license doesn't exist
- `err-unauthorized`: Caller is not the owner

---

#### `toggle-registry`
Enables or disables new methodology registrations (admin only).

**Parameters:** None

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only`: Caller is not the contract owner

---

### Read-Only Functions

#### `get-methodology`
Retrieves complete methodology information.

**Parameters:**
- `methodology-hash` (buff 32): Hash of the methodology

**Returns:** `(response (optional {...}) uint)`

---

#### `get-license`
Retrieves license information for a methodology.

**Parameters:**
- `methodology-hash` (buff 32): Hash of the methodology

**Returns:** `(response (optional {...}) uint)`

---

#### `is-registered`
Checks if a methodology hash is registered.

**Parameters:**
- `methodology-hash` (buff 32): Hash to check

**Returns:** `(response bool uint)`

---

#### `get-methodology-owner`
Gets the owner principal of a methodology.

**Parameters:**
- `methodology-hash` (buff 32): Hash of the methodology

**Returns:** `(response (optional principal) uint)`

---

#### `get-owner-methodologies`
Lists all methodology hashes owned by a principal.

**Parameters:**
- `owner` principal: Owner address to query

**Returns:** `(response (optional (list 100 (buff 32))) uint)`

---

#### `verify-ownership`
Verifies if a principal owns a specific methodology.

**Parameters:**
- `methodology-hash` (buff 32): Hash of the methodology
- `claimed-owner` principal: Address claiming ownership

**Returns:** `(response bool uint)`

---

#### `is-registry-enabled`
Checks if new registrations are currently enabled.

**Parameters:** None

**Returns:** `(response bool uint)`

---

#### `get-contract-owner`
Returns the contract owner's principal.

**Parameters:** None

**Returns:** `(response principal uint)`

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
cd methodVault_contract
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .methodVault get-contract-owner)
```

### Testnet Deployment

1. Configure your deployment settings in `settings/Testnet.toml`

2. Check the deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with your configuration

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## Security Considerations

### Best Practices

1. **Hash Generation**: Always generate SHA256 hashes off-chain using secure, deterministic methods
2. **Private Key Security**: Never expose private keys. Use hardware wallets for mainnet deployments
3. **Hash Uniqueness**: Ensure methodology hashes are unique before registration to avoid collisions
4. **License Terms**: Clearly define licensing terms to avoid legal ambiguity
5. **Ownership Verification**: Always verify ownership before transferring methodologies

### Known Limitations

- Maximum of 100 methodologies per owner (list size limitation)
- Methodology titles are limited to ASCII characters (256 max)
- License terms limited to 512 UTF-8 characters
- No built-in dispute resolution mechanism
- Registry can be disabled by contract owner

### Audit Status

This contract has not undergone a formal security audit. Use at your own risk. Consider engaging a professional auditing firm before mainnet deployment.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Review existing documentation
- Check Clarity language documentation: https://docs.stacks.co/clarity

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
