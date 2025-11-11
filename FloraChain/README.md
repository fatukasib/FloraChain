# FloraChain 🌺

## Decentralized Botanical Garden Succession Protocol

FloraChain is an innovative smart contract system built on the Stacks blockchain for managing succession protocols and seedbank distribution in rare plant cultivation operations. This protocol ensures preservation of endangered botanical specimens when master botanists become unable to maintain their gardens.

## Overview

Rare plant cultivation involves protecting irreplaceable genetic specimens and maintaining biodiversity through careful stewardship. FloraChain provides an automated succession mechanism that activates when master botanists fail to record regular grafting cycles, ensuring plant collections and seedbanks are distributed to designated cultivators.

## Key Features

### 🌱 Arboretum Management
- **Cultivate Arboretum**: Register botanical gardens with rootkeeper guardians
- **Seedbank Distribution**: Allocate rare specimens among cultivators
- **Automated Succession**: Protocol activates based on bloom rhythm cycles

### 🌸 Growth Monitoring
- **Grafting Cycle Records**: Regular status updates from master botanists
- **Bloom Rhythm Tracking**: Configurable monitoring intervals (30-365 days)
- **Rootkeeper Authority**: Authorized guardians can trigger succession protocols

### 🌿 Specimen Types
FloraChain supports distribution of six botanical categories:
- `ORCHID-STRAINS` - Rare orchid genetic lines
- `SEED-VAULTS` - Preserved seed repositories
- `CULTIVARS` - Developed plant varieties
- `PROPAGATION-LAB` - Cloning and tissue culture facilities
- `POLLEN-SAMPLES` - Genetic cross-breeding materials
- `GROWTH-FORMULAS` - Proprietary cultivation techniques

## Contract Functions

### Public Functions

#### `cultivate-arboretum`
```clarity
(cultivate-arboretum (rootkeeper-guardian principal))
```
Establishes a new botanical garden with designated rootkeeper guardian.

**Parameters:**
- `rootkeeper-guardian`: Principal address of backup cultivator

**Returns:** `(ok bool)` on success

---

#### `designate-cultivator`
```clarity
(designate-cultivator (cultivator principal) (seedshare uint) (specimen (string-ascii 14)) (journal (optional (string-utf8 256))))
```
Designates a cultivator and allocates specimen seedshares with optional bloom journal.

**Parameters:**
- `cultivator`: Principal address of inheritor
- `seedshare`: Percentage allocation (1-100)
- `specimen`: Specimen type from valid list
- `journal`: Optional bloom journal entry (max 256 characters)

**Returns:** `(ok bool)` on success

---

#### `record-grafting-cycle`
```clarity
(record-grafting-cycle (optional-bloom (optional uint)))
```
Master botanist records regular cultivation activity with optional custom bloom rhythm.

**Parameters:**
- `optional-bloom`: Optional bloom duration in seconds (defaults to minimum)

**Returns:** `(ok bool)` on success

---

#### `execute-succession-protocol`
```clarity
(execute-succession-protocol (master-botanist principal))
```
Rootkeeper guardian activates succession when grafting interval expires.

**Parameters:**
- `master-botanist`: Principal address of the master botanist

**Returns:** `(ok bool)` on success

---

#### `dormant-arboretum`
```clarity
(dormant-arboretum)
```
Master botanist voluntarily deactivates their arboretum from FloraChain network.

**Returns:** `(ok bool)` on success

---

#### `transplant-rootkeeper`
```clarity
(transplant-rootkeeper (new-rootkeeper principal))
```
Updates the designated rootkeeper guardian for the arboretum.

**Parameters:**
- `new-rootkeeper`: Principal address of new rootkeeper

**Returns:** `(ok bool)` on success

---

### Read-Only Functions

#### `get-arboretum`
Retrieves complete arboretum information including status and seedshare totals.

#### `get-cultivator`
Fetches cultivator allocation details and specimen assignments.

#### `is-arboretum-blooming`
Boolean check for arboretum operational status.

#### `get-botanist-status`
Returns grafting history and bloom rhythm information.

#### `get-valid-specimen-types`
Lists all supported specimen categories.

## Usage Example

```clarity
;; 1. Cultivate a new botanical arboretum
(contract-call? .florachain cultivate-arboretum 'SP2ROOTKEEPER678)

;; 2. Designate cultivators with seedshare allocations
(contract-call? .florachain designate-cultivator 
    'SP2CULTIVATOR1 
    u50 
    "ORCHID-STRAINS" 
    (some u"Rare Paphiopedilum collection - 47 species"))

(contract-call? .florachain designate-cultivator 
    'SP2CULTIVATOR2 
    u50 
    "SEED-VAULTS" 
    (some u"Cryo-preserved endangered species seedbank"))

;; 3. Record regular grafting cycles
(contract-call? .florachain record-grafting-cycle (some u3888000)) ;; 45-day rhythm

;; 4. Rootkeeper executes succession if needed (after rhythm expires)
(contract-call? .florachain execute-succession-protocol 'SP2MASTERBOTANIST)
```

## Technical Specifications

- **Bloom Cycles**: 30-365 days configurable
- **Seedshare Allocation**: 1-100% per cultivator
- **Total Cap**: 100% across all cultivators

---

**Cultivate diversity. Preserve genetics. Bloom eternally. 🌺🌿**