;; FloraChain - Decentralized Botanical Garden Succession Protocol
;; A sophisticated smart contract system for managing succession protocols 
;; and seedbank distribution in rare plant cultivation operations on the Stacks blockchain

;; Error codes
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-ARBORETUM-ALREADY-PLANTED (err u101))
(define-constant ERR-ARBORETUM-NOT-FOUND (err u102))
(define-constant ERR-INVALID-BOTANIST (err u103))
(define-constant ERR-PROTOCOL-ACTIVATED (err u104))
(define-constant ERR-INSUFFICIENT-BLOOMS (err u105))
(define-constant ERR-INVALID-BLOOM-CYCLE (err u106))
(define-constant ERR-ZERO-SEEDSHARE (err u107))
(define-constant ERR-INVALID-ROOTKEEPER (err u108))
(define-constant ERR-INVALID-SPECIMEN-TYPE (err u109))
(define-constant ERR-INVALID-BLOOM-JOURNAL (err u110))
(define-constant ERR-INVALID-SEEDSHARE-RATIO (err u111))

;; Constants for validation
(define-constant VALID-SPECIMEN-TYPES (list 
    "ORCHID-STRAINS"
    "SEED-VAULTS"
    "CULTIVARS"
    "PROPAGATION-LAB"
    "POLLEN-SAMPLES"
    "GROWTH-FORMULAS"
))

(define-constant MAX-SEEDSHARE-RATIO u100)
(define-constant MIN-SEEDSHARE-RATIO u1)
(define-constant MAX-BLOOM-CYCLE u31536000) ;; 365 days in seconds
(define-constant MIN-BLOOM-CYCLE u2592000) ;; 30 days in seconds

;; Data Maps - Core storage structures for FloraChain operations
(define-map florachain-arboretums
    principal
    {
        active: bool,
        rootkeeper-guardian: principal,
        last-protocol-pollination: uint,
        protocol-activated: bool,
        total-seedshares: uint
    }
)

(define-map florachain-cultivators
    { master-botanist: principal, cultivator: principal }
    {
        specimen-seedshare: uint,
        specimen-type: (string-ascii 14),
        bloom-journal: (optional (string-utf8 256))
    }
)

(define-map florachain-botanist-status
    principal
    {
        last-grafting: uint,
        bloom-rhythm: uint
    }
)

;; Define data variables
(define-data-var chief-horticulturist principal tx-sender)
(define-data-var minimum-bloom-rhythm uint MIN-BLOOM-CYCLE)
(define-data-var maximum-bloom-rhythm uint MAX-BLOOM-CYCLE)

;; Private validation functions
(define-private (validate-bloom-journal (journal (optional (string-utf8 256))))
    (match journal
        bloom-entry (and 
            (is-some journal)
            (< (len bloom-entry) u256)
            (> (len bloom-entry) u0)
            (not (is-eq bloom-entry u""))
        )
        true
    )
)

(define-private (validate-specimen-type (specimen (string-ascii 14)))
    (and
        (not (is-eq specimen ""))
        (is-some (index-of VALID-SPECIMEN-TYPES specimen))
    )
)

(define-private (validate-seedshare-ratio (seedshare uint))
    (and 
        (>= seedshare MIN-SEEDSHARE-RATIO)
        (<= seedshare MAX-SEEDSHARE-RATIO)
    )
)

(define-private (validate-bloom-duration (bloom uint))
    (and 
        (>= bloom MIN-BLOOM-CYCLE)
        (<= bloom MAX-BLOOM-CYCLE)
        (> bloom u0)
    )
)

(define-private (sanitize-journal (input (string-utf8 256)))
    (let 
        (
            (default-journal u"INVALID")
        )
        (if (> (len input) u0)
            input
            default-journal
        )
    )
)

(define-private (sanitize-bloom (bloom uint))
    (if (and (>= bloom MIN-BLOOM-CYCLE) (<= bloom MAX-BLOOM-CYCLE))
        bloom
        MIN-BLOOM-CYCLE
    )
)

(define-private (sanitize-seedshare (seedshare uint))
    (if (and (>= seedshare MIN-SEEDSHARE-RATIO) (<= seedshare MAX-SEEDSHARE-RATIO))
        seedshare
        MIN-SEEDSHARE-RATIO
    )
)

;; Public functions - Core FloraChain functionality

;; Establish new botanical garden with FloraChain protocol
(define-public (cultivate-arboretum (rootkeeper-guardian principal))
    (let
        (
            (master-botanist tx-sender)
        )
        (asserts! (not (is-eq rootkeeper-guardian master-botanist)) ERR-INVALID-ROOTKEEPER)
        (asserts! (is-none (map-get? florachain-arboretums master-botanist)) ERR-ARBORETUM-ALREADY-PLANTED)
        (ok (map-set florachain-arboretums
            master-botanist
            {
                active: true,
                rootkeeper-guardian: rootkeeper-guardian,
                last-protocol-pollination: block-height,
                protocol-activated: false,
                total-seedshares: u0
            }
        ))
    )
)

;; Assign arboretum cultivator with comprehensive input validation
(define-public (designate-cultivator (cultivator principal) (seedshare uint) (specimen (string-ascii 14)) (journal (optional (string-utf8 256))))
    (let
        (
            (master-botanist tx-sender)
            (arboretum-data (unwrap! (map-get? florachain-arboretums master-botanist) ERR-ARBORETUM-NOT-FOUND))
            (current-cultivator-data (map-get? florachain-cultivators { master-botanist: master-botanist, cultivator: cultivator }))
            (current-seedshare (default-to u0 (get specimen-seedshare current-cultivator-data)))
            (sanitized-seedshare (sanitize-seedshare seedshare))
            (is-valid-seedshare (validate-seedshare-ratio sanitized-seedshare))
        )
        (asserts! (not (is-eq cultivator master-botanist)) ERR-INVALID-BOTANIST)
        (asserts! (not (get protocol-activated arboretum-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! is-valid-seedshare ERR-ZERO-SEEDSHARE)
        (asserts! (validate-specimen-type specimen) ERR-INVALID-SPECIMEN-TYPE)
        (asserts! (validate-bloom-journal journal) ERR-INVALID-BLOOM-JOURNAL)
        (asserts! (<= (- (+ (get total-seedshares arboretum-data) sanitized-seedshare) current-seedshare) MAX-SEEDSHARE-RATIO) ERR-INVALID-SEEDSHARE-RATIO)
        
        ;; Update total seedshares in arboretum
        (map-set florachain-arboretums
            master-botanist
            (merge arboretum-data { 
                total-seedshares: (- (+ (get total-seedshares arboretum-data) sanitized-seedshare) current-seedshare), 
                last-protocol-pollination: block-height
            })
        )
        
        ;; Set cultivator data
        (ok (map-set florachain-cultivators
            { master-botanist: master-botanist, cultivator: cultivator }
            {
                specimen-seedshare: sanitized-seedshare,
                specimen-type: specimen,
                bloom-journal: journal
            }
        ))
    )
)

;; Submit grafting report with enhanced bloom validation
(define-public (record-grafting-cycle (optional-bloom (optional uint)))
    (let
        (
            (master-botanist tx-sender)
            (current-time block-height)
            (raw-bloom (match optional-bloom
                bloom bloom
                (var-get minimum-bloom-rhythm)
            ))
            (sanitized-bloom (sanitize-bloom raw-bloom))
        )
        (asserts! (validate-bloom-duration sanitized-bloom) ERR-INVALID-BLOOM-CYCLE)
        
        (ok (map-set florachain-botanist-status
            master-botanist
            {
                last-grafting: current-time,
                bloom-rhythm: sanitized-bloom
            }
        ))
    )
)

;; Execute FloraChain succession protocol
(define-public (execute-succession-protocol (master-botanist principal))
    (let
        (
            (rootkeeper tx-sender)
            (arboretum-data (unwrap! (map-get? florachain-arboretums master-botanist) ERR-ARBORETUM-NOT-FOUND))
            (status-data (unwrap! (map-get? florachain-botanist-status master-botanist) ERR-ARBORETUM-NOT-FOUND))
        )
        (asserts! (is-eq rootkeeper (get rootkeeper-guardian arboretum-data)) ERR-ACCESS-DENIED)
        (asserts! (get active arboretum-data) ERR-ACCESS-DENIED)
        (asserts! (not (get protocol-activated arboretum-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! (> block-height (+ (get last-grafting status-data) (get bloom-rhythm status-data))) ERR-ACCESS-DENIED)
        (asserts! (> (get total-seedshares arboretum-data) u0) ERR-INVALID-BOTANIST)
        
        (ok (map-set florachain-arboretums
            master-botanist
            (merge arboretum-data { 
                protocol-activated: true,
                active: false,
                last-protocol-pollination: block-height
            })
        ))
    )
)

;; Deactivate arboretum from FloraChain network
(define-public (dormant-arboretum)
    (let
        (
            (master-botanist tx-sender)
            (arboretum-data (unwrap! (map-get? florachain-arboretums master-botanist) ERR-ARBORETUM-NOT-FOUND))
        )
        (asserts! (not (get protocol-activated arboretum-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set florachain-arboretums
            master-botanist
            (merge arboretum-data { 
                active: false,
                last-protocol-pollination: block-height
            })
        ))
    )
)

;; Update rootkeeper guardian in FloraChain system
(define-public (transplant-rootkeeper (new-rootkeeper principal))
    (let
        (
            (master-botanist tx-sender)
            (arboretum-data (unwrap! (map-get? florachain-arboretums master-botanist) ERR-ARBORETUM-NOT-FOUND))
        )
        (asserts! (not (is-eq new-rootkeeper master-botanist)) ERR-INVALID-ROOTKEEPER)
        (asserts! (not (get protocol-activated arboretum-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set florachain-arboretums
            master-botanist
            (merge arboretum-data { 
                rootkeeper-guardian: new-rootkeeper,
                last-protocol-pollination: block-height
            })
        ))
    )
)

;; Read-only functions - FloraChain data access

;; Get arboretum details from FloraChain registry
(define-read-only (get-arboretum (master-botanist principal))
    (map-get? florachain-arboretums master-botanist)
)

;; Get cultivator details from FloraChain system
(define-read-only (get-cultivator (master-botanist principal) (cultivator principal))
    (map-get? florachain-cultivators { master-botanist: master-botanist, cultivator: cultivator })
)

;; Check if arboretum is blooming in FloraChain network
(define-read-only (is-arboretum-blooming (master-botanist principal))
    (match (map-get? florachain-arboretums master-botanist)
        arboretum-data (and (get active arboretum-data) (not (get protocol-activated arboretum-data)))
        false
    )
)

;; Get botanist status from FloraChain monitoring
(define-read-only (get-botanist-status (master-botanist principal))
    (map-get? florachain-botanist-status master-botanist)
)

;; Get valid specimen types supported by FloraChain
(define-read-only (get-valid-specimen-types)
    VALID-SPECIMEN-TYPES
)

;; Calculate time since last grafting
(define-private (time-since-last-grafting (master-botanist principal))
    (match (map-get? florachain-botanist-status master-botanist)
        status-data (- block-height (get last-grafting status-data))
        u0
    )
)