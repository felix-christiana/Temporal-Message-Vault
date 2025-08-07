;; Temporal Message Vault
;; A smart contract that allows users to store encrypted messages that can only be accessed after a specified time
;; Contract name: temporal-message-vault
(define-constant admin-address tx-sender)
(define-constant error-unauthorized (err u100))
(define-constant error-duplicate-entry (err u101))
(define-constant error-entry-missing (err u102))
(define-constant error-time-locked (err u103))

;; Data variable to store vaults
(define-map message-vaults
    { vault-id: uint }
    {
        creator: principal,
        content: (string-utf8 500),
        release-block: uint,
        has-opened: bool
    }
)

;; Counter for vault IDs
(define-data-var next-vault-id uint u1)

;; Internal function to store vault
(define-private (save-vault (vault-id uint) (content (string-utf8 500)) (release-block uint))
    (begin
        (map-insert message-vaults
            { vault-id: vault-id }
            {
                creator: tx-sender,
                content: content,
                release-block: release-block,
                has-opened: false
            }
        )
        true
    )
)

;; Create a new time vault
(define-public (create-vault (content (string-utf8 500)) (lock-duration uint))
    (let
        (
            (vault-id (var-get next-vault-id))
            (release-block (+ block-height lock-duration))
        )
        (asserts! (> lock-duration u0) (err u104))
        (asserts! (save-vault vault-id content release-block) (err u105))
        (var-set next-vault-id (+ vault-id u1))
        (ok vault-id)
    )
)

;; Open a vault if the release block has been reached
(define-public (open-vault (vault-id uint))
    (let
        (
            (vault (unwrap! (map-get? message-vaults { vault-id: vault-id }) (err u102)))
            (current-block block-height)
        )
        (asserts! (>= current-block (get release-block vault)) error-time-locked)
        (asserts! (is-eq (get creator vault) tx-sender) (err u105))
        (ok (get content vault))
    )
)

;; Get vault information (only creator)
(define-read-only (get-vault-info (vault-id uint))
    (let
        (
            (vault (unwrap! (map-get? message-vaults { vault-id: vault-id }) (err u102)))
        )
        (asserts! (is-eq (get creator vault) tx-sender) (err u105))
        (ok {
            release-block: (get release-block vault),
            has-opened: (get has-opened vault)
        })
    )
)

;; Get total number of vaults
(define-read-only (get-total-vaults)
    (ok (- (var-get next-vault-id) u1))
)