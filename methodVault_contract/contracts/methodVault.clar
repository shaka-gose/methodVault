;; title: methodVault
;; version: 1.0.0
;; summary: Registers the IP of educational methodologies using on-chain hash
;; description: Provides irrefutable proof of ownership for licensing and commercial use

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-registered (err u101))
(define-constant err-not-found (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-hash (err u104))

;; data vars
(define-data-var registry-enabled bool true)

;; data maps
;; Map to store methodology registrations
(define-map methodologies
    (buff 32) ;; methodology hash (SHA256)
    {
        owner: principal,
        title: (string-ascii 256),
        description: (string-utf8 1024),
        registered-at: uint
    }
)

;; Map to track owner's registered methodologies
(define-map owner-methodologies
    principal
    (list 100 (buff 32))
)

;; Map to store licensing information (optional for commercial use)
(define-map methodology-licenses
    (buff 32) ;; methodology hash
    {
        is-licensed: bool,
        license-type: (string-ascii 64),
        terms: (string-utf8 512)
    }
)

;; public functions

;; Register a new educational methodology
(define-public (register-methodology
    (methodology-hash (buff 32))
    (title (string-ascii 256))
    (description (string-utf8 1024)))
    (let
        (
            (existing-entry (map-get? methodologies methodology-hash))
            (current-methodologies (default-to (list) (map-get? owner-methodologies tx-sender)))
        )
        ;; Check if registry is enabled
        (asserts! (var-get registry-enabled) err-unauthorized)

        ;; Check if methodology hash is already registered
        (asserts! (is-none existing-entry) err-already-registered)

        ;; Store the methodology registration
        (map-set methodologies methodology-hash
            {
                owner: tx-sender,
                title: title,
                description: description,
                registered-at: stacks-block-height
            }
        )

        ;; Add to owner's list of methodologies
        (map-set owner-methodologies tx-sender
            (unwrap-panic (as-max-len? (append current-methodologies methodology-hash) u100))
        )

        (ok methodology-hash)
    )
)

;; Transfer ownership of a methodology
(define-public (transfer-methodology
    (methodology-hash (buff 32))
    (new-owner principal))
    (let
        (
            (methodology (unwrap! (map-get? methodologies methodology-hash) err-not-found))
            (current-owner (get owner methodology))
        )
        ;; Check if caller is the current owner
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Update the methodology owner
        (map-set methodologies methodology-hash
            (merge methodology { owner: new-owner })
        )

        ;; Add to new owner's list
        (let
            ((new-owner-methodologies (default-to (list) (map-get? owner-methodologies new-owner))))
            (map-set owner-methodologies new-owner
                (unwrap-panic (as-max-len? (append new-owner-methodologies methodology-hash) u100))
            )
        )

        (ok true)
    )
)

;; Set licensing information for a methodology
(define-public (set-license
    (methodology-hash (buff 32))
    (license-type (string-ascii 64))
    (terms (string-utf8 512)))
    (let
        (
            (methodology (unwrap! (map-get? methodologies methodology-hash) err-not-found))
        )
        ;; Check if caller is the owner
        (asserts! (is-eq tx-sender (get owner methodology)) err-unauthorized)

        ;; Set license information
        (map-set methodology-licenses methodology-hash
            {
                is-licensed: true,
                license-type: license-type,
                terms: terms
            }
        )

        (ok true)
    )
)

;; Revoke licensing (mark as not licensed)
(define-public (revoke-license (methodology-hash (buff 32)))
    (let
        (
            (methodology (unwrap! (map-get? methodologies methodology-hash) err-not-found))
            (license (unwrap! (map-get? methodology-licenses methodology-hash) err-not-found))
        )
        ;; Check if caller is the owner
        (asserts! (is-eq tx-sender (get owner methodology)) err-unauthorized)

        ;; Update license status
        (map-set methodology-licenses methodology-hash
            (merge license { is-licensed: false })
        )

        (ok true)
    )
)

;; Admin function to toggle registry
(define-public (toggle-registry)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set registry-enabled (not (var-get registry-enabled)))
        (ok (var-get registry-enabled))
    )
)

;; read only functions

;; Get methodology information
(define-read-only (get-methodology (methodology-hash (buff 32)))
    (ok (map-get? methodologies methodology-hash))
)

;; Get license information
(define-read-only (get-license (methodology-hash (buff 32)))
    (ok (map-get? methodology-licenses methodology-hash))
)

;; Check if a methodology is registered
(define-read-only (is-registered (methodology-hash (buff 32)))
    (ok (is-some (map-get? methodologies methodology-hash)))
)

;; Get owner of a methodology
(define-read-only (get-methodology-owner (methodology-hash (buff 32)))
    (ok (get owner (map-get? methodologies methodology-hash)))
)

;; Get all methodologies owned by an address
(define-read-only (get-owner-methodologies (owner principal))
    (ok (map-get? owner-methodologies owner))
)

;; Verify ownership
(define-read-only (verify-ownership
    (methodology-hash (buff 32))
    (claimed-owner principal))
    (match (map-get? methodologies methodology-hash)
        methodology (ok (is-eq (get owner methodology) claimed-owner))
        (ok false)
    )
)

;; Check if registry is enabled
(define-read-only (is-registry-enabled)
    (ok (var-get registry-enabled))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)
