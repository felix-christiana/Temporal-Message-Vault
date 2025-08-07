# Temporal Message Vault

A Clarity smart contract for the Stacks blockchain that enables users to create time-locked message vaults. Messages are stored securely and can only be accessed by their creator after a predetermined number of blocks have passed.

## Overview

The Temporal Message Vault contract allows users to:
- Store encrypted or plain text messages with time-based access controls
- Set custom lock durations measured in blockchain blocks
- Retrieve messages only after the specified time period expires
- Maintain privacy with owner-only access to vault contents

## Key Features

- **Time-Locked Access**: Messages remain inaccessible until the specified block height is reached
- **Owner-Only Retrieval**: Only the vault creator can access their stored messages
- **Unique Vault IDs**: Each vault receives a sequential identifier for easy tracking
- **Message Persistence**: Vaults remain stored permanently on the blockchain
- **Privacy Protection**: Vault details are only visible to their creators

## Contract Functions

### Public Functions

#### `create-vault`
Creates a new time-locked message vault.
- **Parameters**: 
  - `content` (string-utf8 500): The message to store
  - `lock-duration` (uint): Number of blocks to lock the vault
- **Returns**: Vault ID on success
- **Requirements**: Lock duration must be greater than 0

#### `open-vault`
Retrieves the message from a vault after the lock period expires.
- **Parameters**: 
  - `vault-id` (uint): The ID of the vault to open
- **Returns**: Vault message content
- **Requirements**: 
  - Current block height must exceed the release block
  - Only the vault creator can access the message

### Read-Only Functions

#### `get-vault-info`
Returns vault metadata for the creator.
- **Parameters**: 
  - `vault-id` (uint): The vault ID to query
- **Returns**: Object containing `release-block` and `has-opened` status
- **Access**: Owner-only

#### `get-total-vaults`
Returns the total number of vaults created.
- **Returns**: Total vault count

## Usage Example

```clarity
;; Create a vault locked for 1000 blocks
(contract-call? .temporal-message-vault create-vault "Hello future self!" u1000)
;; Returns: (ok u1) - vault ID 1 created

;; Check vault information (after 1000+ blocks)
(contract-call? .temporal-message-vault get-vault-info u1)
;; Returns: (ok {release-block: u123456, has-opened: false})

;; Open the vault (after lock period expires)
(contract-call? .temporal-message-vault open-vault u1)
;; Returns: (ok "Hello future self!")
```

## Error Codes

- `u100` (`error-unauthorized`): Unauthorized access attempt
- `u101` (`error-duplicate-entry`): Duplicate entry error
- `u102` (`error-entry-missing`): Vault not found
- `u103` (`error-time-locked`): Vault still locked
- `u104`: Invalid lock duration (must be > 0)
- `u105`: Operation failed

## Block Time Considerations

On the Stacks blockchain, blocks are mined approximately every 10 minutes. Plan your lock durations accordingly:
- 6 blocks ≈ 1 hour
- 144 blocks ≈ 1 day
- 1008 blocks ≈ 1 week
- 4320 blocks ≈ 1 month

## Security Notes

- Messages are stored on-chain and visible to anyone who can read the blockchain state
- Consider encrypting sensitive content before storing
- Only the vault creator can retrieve messages, but blockchain data is public
- Vault contents cannot be modified after creation

