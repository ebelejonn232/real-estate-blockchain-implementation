(define-constant err-invalid-amount (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-project-not-found (err u102))

(define-data-var project-counter uint u0)

(define-map blockchain-projects
  { project-id: uint }
  {
    consultant: principal,
    project-name: (string-ascii 50),
    use-case-type: (string-ascii 40),
    implementation-phase: (string-ascii 20),
    investment-amount: uint
  }
)

(define-map use-case-identification
  { project-id: uint, usecase-id: uint }
  {
    usecase-name: (string-ascii 50),
    business-value: (string-ascii 60),
    technical-feasibility: uint,
    identified-date: uint
  }
)

(define-map pilot-development
  { project-id: uint, pilot-id: uint }
  {
    pilot-name: (string-ascii 40),
    development-status: (string-ascii 20),
    budget-allocated: uint,
    timeline-weeks: uint
  }
)

(define-map smart-contract-creation
  { project-id: uint, contract-id: uint }
  {
    contract-name: (string-ascii 40),
    contract-type: (string-ascii 30),
    deployment-status: (string-ascii 20),
    gas-estimate: uint
  }
)

(define-map system-integration
  { project-id: uint, integration-id: uint }
  {
    system-name: (string-ascii 40),
    integration-type: (string-ascii 30),
    api-endpoints: uint,
    integration-status: (string-ascii 20)
  }
)

(define-public (create-project
  (project-name (string-ascii 50))
  (usecase-type (string-ascii 40))
  (investment uint))
  (let ((project-id (var-get project-counter)))
    (asserts! (> investment u0) err-invalid-amount)
    (map-set blockchain-projects
      { project-id: project-id }
      {
        consultant: tx-sender,
        project-name: project-name,
        use-case-type: usecase-type,
        implementation-phase: "planning",
        investment-amount: investment
      }
    )
    (var-set project-counter (+ project-id u1))
    (ok project-id)
  )
)

(define-public (identify-usecase
  (project-id uint)
  (usecase-id uint)
  (usecase-name (string-ascii 50))
  (business-value (string-ascii 60))
  (feasibility uint))
  (let ((project (map-get? blockchain-projects { project-id: project-id })))
    (asserts! (is-some project) err-project-not-found)
    (asserts! (is-eq tx-sender (get consultant (unwrap-panic project))) err-unauthorized)
    (asserts! (and (>= feasibility u0) (<= feasibility u100)) err-invalid-amount)
    (map-set use-case-identification
      { project-id: project-id, usecase-id: usecase-id }
      {
        usecase-name: usecase-name,
        business-value: business-value,
        technical-feasibility: feasibility,
        identified-date: burn-block-height
      }
    )
    (ok true)
  )
)

(define-public (start-pilot
  (project-id uint)
  (pilot-id uint)
  (pilot-name (string-ascii 40))
  (budget uint)
  (weeks uint))
  (let ((project (map-get? blockchain-projects { project-id: project-id })))
    (asserts! (is-some project) err-project-not-found)
    (asserts! (is-eq tx-sender (get consultant (unwrap-panic project))) err-unauthorized)
    (map-set pilot-development
      { project-id: project-id, pilot-id: pilot-id }
      {
        pilot-name: pilot-name,
        development-status: "in-progress",
        budget-allocated: budget,
        timeline-weeks: weeks
      }
    )
    (map-set blockchain-projects
      { project-id: project-id }
      (merge (unwrap-panic project) { implementation-phase: "pilot" })
    )
    (ok true)
  )
)

(define-public (create-contract
  (project-id uint)
  (contract-id uint)
  (contract-name (string-ascii 40))
  (contract-type (string-ascii 30))
  (gas-estimate uint))
  (let ((project (map-get? blockchain-projects { project-id: project-id })))
    (asserts! (is-some project) err-project-not-found)
    (asserts! (is-eq tx-sender (get consultant (unwrap-panic project))) err-unauthorized)
    (map-set smart-contract-creation
      { project-id: project-id, contract-id: contract-id }
      {
        contract-name: contract-name,
        contract-type: contract-type,
        deployment-status: "development",
        gas-estimate: gas-estimate
      }
    )
    (ok true)
  )
)

(define-public (integrate-system
  (project-id uint)
  (integration-id uint)
  (system-name (string-ascii 40))
  (integration-type (string-ascii 30))
  (endpoint-count uint))
  (let ((project (map-get? blockchain-projects { project-id: project-id })))
    (asserts! (is-some project) err-project-not-found)
    (asserts! (is-eq tx-sender (get consultant (unwrap-panic project))) err-unauthorized)
    (map-set system-integration
      { project-id: project-id, integration-id: integration-id }
      {
        system-name: system-name,
        integration-type: integration-type,
        api-endpoints: endpoint-count,
        integration-status: "configured"
      }
    )
    (map-set blockchain-projects
      { project-id: project-id }
      (merge (unwrap-panic project) { implementation-phase: "production" })
    )
    (ok true)
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? blockchain-projects { project-id: project-id })
)

(define-read-only (get-usecase (project-id uint) (usecase-id uint))
  (map-get? use-case-identification { project-id: project-id, usecase-id: usecase-id })
)

(define-read-only (get-contract (project-id uint) (contract-id uint))
  (map-get? smart-contract-creation { project-id: project-id, contract-id: contract-id })
)
