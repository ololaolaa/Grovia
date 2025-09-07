# Grovia Resource Management Contract

A Clarity smart contract for managing community garden resources, seed investments, harvest distributions, and gardener coordination on the Stacks blockchain.

## Overview

The Grovia contract enables decentralized management of a community garden system where:
- Gardeners can contribute seeds (STX tokens) to a shared seed bank
- Registered gardeners can collect harvest shares
- A head gardener manages permissions and garden operations
- The garden can be opened/closed seasonally

## Features

### Core Functionality
- **Seed Banking**: Community members contribute STX tokens representing seeds
- **Harvest Distribution**: Registered gardeners can collect their fair share
- **Gardener Registration**: Head gardener manages who can participate
- **Seasonal Controls**: Garden can be closed/opened for different seasons
- **Emergency Distribution**: Head gardener can distribute seeds in emergencies

### Access Control
- **Head Gardener**: Full administrative control (contract deployer)
- **Registered Gardeners**: Can collect harvests
- **Public**: Can contribute seeds and view garden statistics

## Contract Architecture

### Constants
```clarity
HEAD_GARDENER = tx-sender  ; Contract deployer becomes head gardener
Error codes: u400-u405     ; Various validation errors
```

### Data Storage
- `seed-bank-total`: Total STX in the seed bank
- `garden-closed-for-season`: Boolean flag for seasonal operations
- `total-seed-investments`: Cumulative seed contributions
- `total-harvest-distributed`: Cumulative harvest distributions
- `registered-gardeners`: Map of approved gardener addresses
- `gardener-seed-contributions`: Individual contribution tracking
- `harvest-distributions`: Individual harvest collection tracking

## Function Reference

### Public Functions

#### `establish-community-garden()`
**Access**: Head gardener only  
**Purpose**: Initialize the community garden (one-time setup)  
**Returns**: `(ok true)` on success

#### `contribute-seeds(seed-count: uint)`
**Access**: Anyone  
**Purpose**: Contribute STX tokens to the seed bank  
**Parameters**: 
- `seed-count`: Amount of STX to contribute (must be > 0)
**Returns**: `(ok seed-count)` on success  
**Transfers**: STX from caller to contract

#### `collect-harvest(harvest-amount: uint)`
**Access**: Registered gardeners and head gardener  
**Purpose**: Withdraw STX from the seed bank as harvest  
**Parameters**:
- `harvest-amount`: Amount of STX to withdraw (must be > 0)
**Returns**: `(ok harvest-amount)` on success  
**Transfers**: STX from contract to caller

#### `emergency-seed-distribution(seed-amount: uint, beneficiary: principal)`
**Access**: Head gardener only  
**Purpose**: Emergency distribution of seeds to any address  
**Parameters**:
- `seed-amount`: Amount of STX to distribute
- `beneficiary`: Recipient address
**Returns**: `(ok seed-amount)` on success

#### `register-gardener(new-gardener: principal)`
**Access**: Head gardener only  
**Purpose**: Add a new gardener to the registry  
**Parameters**:
- `new-gardener`: Address to register
**Returns**: `(ok true)` on success

#### `unregister-gardener(gardener: principal)`
**Access**: Head gardener only  
**Purpose**: Remove a gardener from the registry  
**Parameters**:
- `gardener`: Address to unregister
**Returns**: `(ok true)` on success

#### `set-garden-season-status(closed-for-season: bool)`
**Access**: Head gardener only  
**Purpose**: Open or close the garden for seasonal operations  
**Parameters**:
- `closed-for-season`: `true` to close, `false` to open
**Returns**: `(ok closed-for-season)` on success

### Read-Only Functions

#### `get-seed-bank-total()`
Returns the current total STX in the seed bank.

#### `get-garden-statistics()`
Returns comprehensive garden statistics:
```clarity
{
  seed-bank: uint,           ; Current seed bank balance
  closed: bool,              ; Garden seasonal status
  total-investments: uint,   ; Cumulative contributions
  total-distributed: uint    ; Cumulative distributions
}
```

#### `check-gardener-registration(gardener: principal)`
Check if an address is a registered gardener.

#### `get-gardener-contributions(gardener: principal)`
Get total seed contributions for a specific gardener.

#### `get-gardener-harvests(gardener: principal)`
Get total harvest collections for a specific gardener.

#### `get-head-gardener()`
Returns the head gardener's address.

#### `is-garden-closed()`
Check if the garden is currently closed for the season.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u400 | ERR_NOT_PERMITTED | Caller lacks required permissions |
| u401 | ERR_INSUFFICIENT_SEEDS | Seed bank has insufficient balance |
| u402 | ERR_INVALID_SEED_COUNT | Invalid seed count (must be > 0) |
| u403 | ERR_GARDEN_CLOSED | Garden is closed for the season |
| u404 | ERR_GARDENER_ALREADY_REGISTERED | Gardener is already registered |
| u405 | ERR_GARDENER_NOT_REGISTERED | Gardener is not registered |

## Usage Examples

### Initial Setup
```clarity
;; Deploy contract (caller becomes head gardener)
(contract-call? .community-garden establish-community-garden)

;; Register gardeners
(contract-call? .community-garden register-gardener 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)
(contract-call? .community-garden register-gardener 'SP2JXKMSH007NPYAQHKJPQMAQYAD90NQGTVJVQ02B)
```

### Contributing Seeds
```clarity
;; Contribute 1000 microSTX to the seed bank
(contract-call? .community-garden contribute-seeds u1000)
```

### Collecting Harvest
```clarity
;; Collect 500 microSTX harvest (must be registered gardener)
(contract-call? .community-garden collect-harvest u500)
```

### Seasonal Management
```clarity
;; Close garden for winter
(contract-call? .community-garden set-garden-season-status true)

;; Reopen for spring
(contract-call? .community-garden set-garden-season-status false)
```

## Security Considerations

### Access Control
- Only the head gardener (contract deployer) can manage gardener registrations
- Only registered gardeners can collect harvests
- Emergency distributions require head gardener authorization

### Token Safety
- All STX transfers use the built-in `stx-transfer?` function
- Contract validates sufficient balance before distributions
- Prevents invalid amounts (must be > 0)

### Operational Security
- Garden can be closed to prevent operations during maintenance
- Comprehensive error handling prevents unexpected states
- All state changes are atomic

## Deployment Guide

1. **Deploy Contract**: Use Stacks CLI or web interface
2. **Initialize Garden**: Call `establish-community-garden()`
3. **Register Gardeners**: Add community members using `register-gardener()`
4. **Open Garden**: Ensure `garden-closed-for-season` is `false`
5. **Monitor Operations**: Use read-only functions to track activity