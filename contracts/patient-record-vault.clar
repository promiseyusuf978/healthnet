;; Patient Record Vault - Immutable Health Records System
;; A secure blockchain-based system for storing and managing patient health records
;; Ensures immutable, authenticated access to medical data with proper permissions

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PATIENT-NOT-FOUND (err u101))
(define-constant ERR-RECORD-NOT-FOUND (err u102))
(define-constant ERR-PROVIDER-NOT-AUTHORIZED (err u103))
(define-constant ERR-INVALID-PATIENT-ID (err u104))
(define-constant ERR-INVALID-RECORD-ID (err u105))
(define-constant ERR-RECORD-ALREADY-EXISTS (err u106))
(define-constant ERR-EMERGENCY-ACCESS-DENIED (err u107))
(define-constant ERR-AUDIT-LOG-FAILED (err u108))
(define-constant ERR-PATIENT-ALREADY-REGISTERED (err u109))
(define-constant ERR-INVALID-HASH (err u110))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Access levels
(define-constant ACCESS-NONE u0)
(define-constant ACCESS-READ u1)
(define-constant ACCESS-WRITE u2)
(define-constant ACCESS-FULL u3)

;; Record types
(define-constant RECORD-TYPE-GENERAL u1)
(define-constant RECORD-TYPE-EMERGENCY u2)
(define-constant RECORD-TYPE-PRESCRIPTION u3)
(define-constant RECORD-TYPE-LAB-RESULT u4)
(define-constant RECORD-TYPE-DIAGNOSTIC u5)

;; Data structures
(define-map patients
  { patient-id: uint }
  {
    patient-address: principal,
    name-hash: (buff 32),
    date-of-birth-hash: (buff 32),
    emergency-contact-hash: (buff 32),
    created-at: uint,
    is-active: bool
  }
)

(define-map medical-records
  { record-id: uint }
  {
    patient-id: uint,
    provider-address: principal,
    record-type: uint,
    data-hash: (buff 32),
    metadata-hash: (buff 32),
    created-at: uint,
    is-encrypted: bool,
    emergency-accessible: bool
  }
)

(define-map healthcare-providers
  { provider-address: principal }
  {
    provider-id: uint,
    name-hash: (buff 32),
    license-hash: (buff 32),
    specialization: uint,
    verified: bool,
    created-at: uint
  }
)

(define-map patient-permissions
  { patient-id: uint, provider-address: principal }
  {
    access-level: uint,
    granted-at: uint,
    expires-at: uint,
    granted-by: principal
  }
)

(define-map access-audit-log
  { log-id: uint }
  {
    patient-id: uint,
    record-id: uint,
    accessor-address: principal,
    access-type: uint,
    timestamp: uint,
    emergency-access: bool
  }
)

;; Counter variables
(define-data-var next-patient-id uint u1)
(define-data-var next-record-id uint u1)
(define-data-var next-provider-id uint u1)
(define-data-var next-log-id uint u1)

;; Emergency access settings
(define-data-var emergency-access-enabled bool true)
(define-map emergency-contacts
  { patient-id: uint }
  { contact-address: principal, relationship: uint }
)

;; Private helper functions
(define-private (is-valid-patient-id (patient-id uint))
  (< patient-id (var-get next-patient-id))
)

(define-private (is-valid-record-id (record-id uint))
  (< record-id (var-get next-record-id))
)

(define-private (patient-exists (patient-id uint))
  (is-some (map-get? patients { patient-id: patient-id }))
)

(define-private (record-exists (record-id uint))
  (is-some (map-get? medical-records { record-id: record-id }))
)

(define-private (is-authorized-provider (provider-address principal))
  (match (map-get? healthcare-providers { provider-address: provider-address })
    provider-info (get verified provider-info)
    false
  )
)

(define-private (has-patient-permission (patient-id uint) (provider-address principal) (required-access uint))
  (match (map-get? patient-permissions { patient-id: patient-id, provider-address: provider-address })
    permission-info
    (and
      (>= (get access-level permission-info) required-access)
      (< stacks-block-height (get expires-at permission-info))
    )
    false
  )
)

(define-private (is-patient-owner (patient-id uint) (address principal))
  (match (map-get? patients { patient-id: patient-id })
    patient-info (is-eq (get patient-address patient-info) address)
    false
  )
)

(define-private (log-access-attempt (patient-id uint) (record-id uint) (accessor principal) (access-type uint) (emergency bool))
  (let
    (
      (log-id (var-get next-log-id))
    )
    (map-set access-audit-log
      { log-id: log-id }
      {
        patient-id: patient-id,
        record-id: record-id,
        accessor-address: accessor,
        access-type: access-type,
        timestamp: stacks-block-height,
        emergency-access: emergency
      }
    )
    (var-set next-log-id (+ log-id u1))
    (ok log-id)
  )
)

;; Public functions

;; Register a new patient
(define-public (register-patient (name-hash (buff 32)) (date-of-birth-hash (buff 32)) (emergency-contact-hash (buff 32)))
  (let
    (
      (patient-id (var-get next-patient-id))
    )
    (asserts! (is-eq (len name-hash) u32) ERR-INVALID-HASH)
    (asserts! (is-eq (len date-of-birth-hash) u32) ERR-INVALID-HASH)
    (asserts! (is-eq (len emergency-contact-hash) u32) ERR-INVALID-HASH)
    
    (map-set patients
      { patient-id: patient-id }
      {
        patient-address: tx-sender,
        name-hash: name-hash,
        date-of-birth-hash: date-of-birth-hash,
        emergency-contact-hash: emergency-contact-hash,
        created-at: stacks-block-height,
        is-active: true
      }
    )
    
    (var-set next-patient-id (+ patient-id u1))
    (ok patient-id)
  )
)

;; Register a healthcare provider
(define-public (register-provider (name-hash (buff 32)) (license-hash (buff 32)) (specialization uint))
  (let
    (
      (provider-id (var-get next-provider-id))
    )
    (asserts! (is-eq (len name-hash) u32) ERR-INVALID-HASH)
    (asserts! (is-eq (len license-hash) u32) ERR-INVALID-HASH)
    
    (map-set healthcare-providers
      { provider-address: tx-sender }
      {
        provider-id: provider-id,
        name-hash: name-hash,
        license-hash: license-hash,
        specialization: specialization,
        verified: false,
        created-at: stacks-block-height
      }
    )
    
    (var-set next-provider-id (+ provider-id u1))
    (ok provider-id)
  )
)

;; Verify a healthcare provider (only contract owner)
(define-public (verify-provider (provider-address principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? healthcare-providers { provider-address: provider-address })) ERR-PROVIDER-NOT-AUTHORIZED)
    
    (map-set healthcare-providers
      { provider-address: provider-address }
      (merge (unwrap-panic (map-get? healthcare-providers { provider-address: provider-address }))
        { verified: true }
      )
    )
    
    (ok true)
  )
)

;; Grant access permissions to a provider
(define-public (grant-provider-access (patient-id uint) (provider-address principal) (access-level uint) (duration uint))
  (begin
    (asserts! (is-valid-patient-id patient-id) ERR-INVALID-PATIENT-ID)
    (asserts! (patient-exists patient-id) ERR-PATIENT-NOT-FOUND)
    (asserts! (is-patient-owner patient-id tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-authorized-provider provider-address) ERR-PROVIDER-NOT-AUTHORIZED)
    (asserts! (<= access-level ACCESS-FULL) ERR-NOT-AUTHORIZED)
    
    (map-set patient-permissions
      { patient-id: patient-id, provider-address: provider-address }
      {
        access-level: access-level,
        granted-at: stacks-block-height,
        expires-at: (+ stacks-block-height duration),
        granted-by: tx-sender
      }
    )
    
    (ok true)
  )
)

;; Add a new medical record
(define-public (add-medical-record (patient-id uint) (record-type uint) (data-hash (buff 32)) (metadata-hash (buff 32)) (is-encrypted bool) (emergency-accessible bool))
  (let
    (
      (record-id (var-get next-record-id))
    )
    (asserts! (is-valid-patient-id patient-id) ERR-INVALID-PATIENT-ID)
    (asserts! (patient-exists patient-id) ERR-PATIENT-NOT-FOUND)
    (asserts! (is-eq (len data-hash) u32) ERR-INVALID-HASH)
    (asserts! (is-eq (len metadata-hash) u32) ERR-INVALID-HASH)
    (asserts! (or (is-patient-owner patient-id tx-sender) 
                  (has-patient-permission patient-id tx-sender ACCESS-WRITE)) ERR-NOT-AUTHORIZED)
    
    (map-set medical-records
      { record-id: record-id }
      {
        patient-id: patient-id,
        provider-address: tx-sender,
        record-type: record-type,
        data-hash: data-hash,
        metadata-hash: metadata-hash,
        created-at: stacks-block-height,
        is-encrypted: is-encrypted,
        emergency-accessible: emergency-accessible
      }
    )
    
    (var-set next-record-id (+ record-id u1))
    (unwrap! (log-access-attempt patient-id record-id tx-sender ACCESS-WRITE false) ERR-AUDIT-LOG-FAILED)
    (ok record-id)
  )
)

;; Get medical record (with access control)
(define-read-only (get-medical-record (record-id uint))
  (begin
    (asserts! (is-valid-record-id record-id) ERR-INVALID-RECORD-ID)
    (asserts! (record-exists record-id) ERR-RECORD-NOT-FOUND)
    
    (match (map-get? medical-records { record-id: record-id })
      record-info
      (let
        (
          (patient-id (get patient-id record-info))
        )
        (asserts! (or (is-patient-owner patient-id tx-sender)
                      (has-patient-permission patient-id tx-sender ACCESS-READ)) ERR-NOT-AUTHORIZED)
        (ok record-info)
      )
      ERR-RECORD-NOT-FOUND
    )
  )
)

;; Emergency access to medical records
(define-public (emergency-access-record (record-id uint) (emergency-code (buff 32)))
  (begin
    (asserts! (var-get emergency-access-enabled) ERR-EMERGENCY-ACCESS-DENIED)
    (asserts! (is-valid-record-id record-id) ERR-INVALID-RECORD-ID)
    (asserts! (record-exists record-id) ERR-RECORD-NOT-FOUND)
    (asserts! (is-authorized-provider tx-sender) ERR-PROVIDER-NOT-AUTHORIZED)
    
    (match (map-get? medical-records { record-id: record-id })
      record-info
      (let
        (
          (patient-id (get patient-id record-info))
        )
        (asserts! (get emergency-accessible record-info) ERR-EMERGENCY-ACCESS-DENIED)
        (unwrap! (log-access-attempt patient-id record-id tx-sender ACCESS-READ true) ERR-AUDIT-LOG-FAILED)
        (ok record-info)
      )
      ERR-RECORD-NOT-FOUND
    )
  )
)

;; Get patient information
(define-read-only (get-patient-info (patient-id uint))
  (begin
    (asserts! (is-valid-patient-id patient-id) ERR-INVALID-PATIENT-ID)
    (asserts! (patient-exists patient-id) ERR-PATIENT-NOT-FOUND)
    (asserts! (is-patient-owner patient-id tx-sender) ERR-NOT-AUTHORIZED)
    
    (ok (unwrap-panic (map-get? patients { patient-id: patient-id })))
  )
)

;; Get provider information
(define-read-only (get-provider-info (provider-address principal))
  (match (map-get? healthcare-providers { provider-address: provider-address })
    provider-info (ok provider-info)
    ERR-PROVIDER-NOT-AUTHORIZED
  )
)

;; Get access permissions
(define-read-only (get-access-permissions (patient-id uint) (provider-address principal))
  (begin
    (asserts! (is-valid-patient-id patient-id) ERR-INVALID-PATIENT-ID)
    (asserts! (or (is-patient-owner patient-id tx-sender) (is-eq provider-address tx-sender)) ERR-NOT-AUTHORIZED)
    
    (match (map-get? patient-permissions { patient-id: patient-id, provider-address: provider-address })
      permission-info (ok permission-info)
      ERR-NOT-AUTHORIZED
    )
  )
)

;; Revoke provider access
(define-public (revoke-provider-access (patient-id uint) (provider-address principal))
  (begin
    (asserts! (is-valid-patient-id patient-id) ERR-INVALID-PATIENT-ID)
    (asserts! (is-patient-owner patient-id tx-sender) ERR-NOT-AUTHORIZED)
    
    (map-delete patient-permissions { patient-id: patient-id, provider-address: provider-address })
    (ok true)
  )
)

;; Get audit log entry
(define-read-only (get-audit-log-entry (log-id uint))
  (match (map-get? access-audit-log { log-id: log-id })
    log-entry
    (let
      (
        (patient-id (get patient-id log-entry))
      )
      (asserts! (or (is-patient-owner patient-id tx-sender) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
      (ok log-entry)
    )
    ERR-AUDIT-LOG-FAILED
  )
)

;; Toggle emergency access (contract owner only)
(define-public (toggle-emergency-access (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set emergency-access-enabled enabled)
    (ok enabled)
  )
)

;; Get contract stats
(define-read-only (get-contract-stats)
  (ok {
    total-patients: (- (var-get next-patient-id) u1),
    total-records: (- (var-get next-record-id) u1),
    total-providers: (- (var-get next-provider-id) u1),
    total-audit-logs: (- (var-get next-log-id) u1),
    emergency-access-enabled: (var-get emergency-access-enabled)
  })
)

